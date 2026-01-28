// lib/services/settings_service.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:worldtime/features/clock/models/clock_type.dart';

/// 設定管理サービス（メモリベース、同期処理）
class SettingsService extends ChangeNotifier {
  // シングルトンパターン
  static final SettingsService instance = SettingsService._internal();

  SettingsService._internal();

  factory SettingsService() => instance;

  // SharedPreferencesのキー
  static const String _themeModeKey = 'theme_mode';
  static const String _clockTypeKey = 'clock_type';
  static const String _showSecondsKey = 'show_seconds';

  // メモリ上の設定値
  ThemeMode _themeMode = ThemeMode.system;
  ClockType _clockType = ClockType.digital;
  bool _showSeconds = false;

  bool _isInitialized = false;

  // 変更通知用のコールバック（テーマ変更時にMaterialAppを再構築するため）
  VoidCallback? onThemeChanged;

  /// 初期化（アプリ起動時に一度だけ呼ぶ）
  Future<void> initialize() async {
    if (_isInitialized) return;

    final prefs = await SharedPreferences.getInstance();

    // テーマモードを読み込み
    final themeModeIndex = prefs.getInt(_themeModeKey);
    if (themeModeIndex != null && themeModeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeModeIndex];
    }

    // 時計タイプを読み込み
    final clockTypeIndex = prefs.getInt(_clockTypeKey);
    if (clockTypeIndex != null && clockTypeIndex < ClockType.values.length) {
      _clockType = ClockType.values[clockTypeIndex];
    }

    // 秒表示設定を読み込み
    _showSeconds = prefs.getBool(_showSecondsKey) ?? false;

    _isInitialized = true;
    notifyListeners(); // 初期化完了を通知
  }

  // ゲッター
  ThemeMode get themeMode => _themeMode;
  ClockType get clockType => _clockType;
  bool get showSeconds => _showSeconds;

  /// テーマモードを設定
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode.index);

    // テーマ変更を通知
    onThemeChanged?.call();
    notifyListeners(); // リスナーにも通知
  }

  /// 時計タイプを設定
  Future<void> setClockType(ClockType type) async {
    _clockType = type;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_clockTypeKey, type.index);
    notifyListeners(); // 変更を通知
  }

  /// 秒表示を設定
  Future<void> setShowSeconds(bool show) async {
    _showSeconds = show;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showSecondsKey, show);
    notifyListeners(); // 変更を通知
  }
}