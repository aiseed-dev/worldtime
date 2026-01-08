// lib/services/speech_service.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// 音声認識サービス（シングルトン）
/// 複数の画面で同時に初期化されることを防ぐ
class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  static SpeechService get instance => _instance;

  final SpeechToText _speech = SpeechToText();
  bool _isInitialized = false;
  bool _speechEnabled = false;

  // ステータス変更を通知するストリームコントローラー
  final _statusController = StreamController<String>.broadcast();
  final _errorController = StreamController<SpeechRecognitionError>.broadcast();

  bool get isInitialized => _isInitialized;
  bool get speechEnabled => _speechEnabled;
  SpeechToText get speech => _speech;

  /// ステータス変更を購読するストリーム
  Stream<String> get statusStream => _statusController.stream;

  /// エラーを購読するストリーム
  Stream<SpeechRecognitionError> get errorStream => _errorController.stream;

  /// 音声認識を初期化（一度だけ）
  Future<bool> initialize() async {
    if (_isInitialized) {
      debugPrint(
        'SpeechService: Already initialized, speechEnabled=$_speechEnabled',
      );
      return _speechEnabled;
    }

    debugPrint('SpeechService: Initializing...');
    try {
      _speechEnabled = await _speech.initialize(
        onStatus: (status) {
          debugPrint('SpeechService status: $status');
          _statusController.add(status);
        },
        onError: (error) {
          debugPrint('SpeechService error: $error');
          _errorController.add(error);
        },
      );
      _isInitialized = true;
      debugPrint('SpeechService: Initialized, speechEnabled=$_speechEnabled');
    } catch (e) {
      debugPrint('SpeechService: Initialize failed: $e');
      _speechEnabled = false;
      _isInitialized = true; // 失敗しても再試行しない
    }
    return _speechEnabled;
  }

  /// 音声入力を開始
  Future<void> listen({
    required void Function(SpeechRecognitionResult) onResult,
    String localeId = 'ja_JP',
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    if (!_speechEnabled) {
      debugPrint('SpeechService: Speech not enabled');
      return;
    }
    await _speech.listen(
      onResult: onResult,
      localeId: localeId,
      listenFor: listenFor,
      pauseFor: pauseFor,
    );
  }

  /// 音声入力を停止
  Future<void> stop() async {
    await _speech.stop();
  }

  /// リスニング中かどうか
  bool get isListening => _speech.isListening;
}
