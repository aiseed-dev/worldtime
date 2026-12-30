// lib/services/tts_service.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Text-to-Speech サービス（シングルトン）
class TtsService extends ChangeNotifier {
  // シングルトンパターン
  static final TtsService instance = TtsService._internal();

  TtsService._internal();

  factory TtsService() => instance;

  // SharedPreferencesのキー
  static const String _ttsEnabledKey = 'tts_enabled';

  // FlutterTts インスタンス
  final FlutterTts _flutterTts = FlutterTts();

  // 状態
  bool _isEnabled = false;
  bool _isInitialized = false;
  bool _isSpeaking = false;
  bool _isSupported = false;

  // ゲッター
  bool get isEnabled => _isEnabled;
  bool get isSpeaking => _isSpeaking;
  bool get isSupported => _isSupported;

  /// 初期化（アプリ起動時に一度だけ呼ぶ）
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Linux desktopはTTS未サポート（WebではPlatformが使えないため先にkIsWebを確認）
    if (!kIsWeb && Platform.isLinux) {
      debugPrint('TTS: Linux desktop is not supported');
      _isSupported = false;
      _isInitialized = true;
      return;
    }

    // 設定を読み込み
    final prefs = await SharedPreferences.getInstance();
    _isEnabled = prefs.getBool(_ttsEnabledKey) ?? false;

    try {
      // iOSの既定カテゴリは消音モードで無音になるため、再生用カテゴリにする。
      // 他アプリの音楽は止めずに重ねて読み上げる。
      if (!kIsWeb && Platform.isIOS) {
        await _flutterTts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playback,
          [IosTextToSpeechAudioCategoryOptions.mixWithOthers],
        );
      }

      // TTS エンジンの設定
      await _flutterTts.setLanguage('ja-JP');
      await _flutterTts.setSpeechRate(0.5); // 読み上げ速度（0.0〜1.0）
      await _flutterTts.setVolume(1.0); // 音量（0.0〜1.0）
      await _flutterTts.setPitch(1.0); // ピッチ（0.5〜2.0）

      // コールバック設定
      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
        notifyListeners();
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });

      _flutterTts.setCancelHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });

      _flutterTts.setErrorHandler((msg) {
        debugPrint('TTS Error: $msg');
        _isSpeaking = false;
        notifyListeners();
      });

      _isSupported = true;
    } catch (e) {
      debugPrint('TTS initialization failed: $e');
      _isSupported = false;
    }

    _isInitialized = true;
    notifyListeners();
  }

  /// 音声読み上げの有効/無効を設定
  Future<void> setEnabled(bool enabled) async {
    _isEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_ttsEnabledKey, enabled);
    notifyListeners();
  }

  /// テキストを読み上げ
  Future<void> speak(String text) async {
    if (!_isEnabled || !_isSupported) return;
    if (!_isInitialized) await initialize();

    // 現在読み上げ中なら停止
    if (_isSpeaking) {
      await stop();
    }

    await _flutterTts.speak(text);
  }

  /// 複数のテキストを順番に読み上げ（各項目の間に少し間を置く）
  Future<void> speakList(List<String> texts) async {
    if (!_isEnabled || !_isSupported) return;
    if (!_isInitialized) await initialize();

    // 現在読み上げ中なら停止
    if (_isSpeaking) {
      await stop();
    }

    // 全てのテキストを連結して読み上げ（読点で区切る）
    final combinedText = texts.join('、');
    await _flutterTts.speak(combinedText);
  }

  /// 読み上げを停止
  Future<void> stop() async {
    if (!_isSupported) return;
    await _flutterTts.stop();
    _isSpeaking = false;
    notifyListeners();
  }

  /// 時刻を読み上げ用テキストに変換（24時間表記）
  static String formatTimeForSpeech(int hour, int minute) {
    return '$hour時$minute分';
  }

  /// 時差を読み上げ用テキストに変換（totalMinutesDiff: 時差の合計分数）
  static String formatTimeDifferenceForSpeech(int totalMinutesDiff) {
    if (totalMinutesDiff == 0) {
      return '時差なし';
    }

    // -60分未満の負の時差でも符号が正しく出るよう、合計分数から判定する
    final sign = totalMinutesDiff >= 0 ? 'プラス' : 'マイナス';
    final absHours = totalMinutesDiff.abs() ~/ 60;
    final absMinutes = totalMinutesDiff.abs() % 60;

    if (absMinutes == 0) {
      return '$sign$absHours時間';
    } else {
      return '$sign$absHours時間$absMinutes分';
    }
  }
}
