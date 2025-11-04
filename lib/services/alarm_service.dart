// lib/services/alarm_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/alarm.dart';
import '../services/favorite_service.dart';

/// アラーム管理サービス（メモリベース、同期処理）
class AlarmService {
  // シングルトンパターン
  static final AlarmService instance = AlarmService._internal();

  AlarmService._internal();

  factory AlarmService() => instance;

  static const String _alarmsKey = 'alarms';
  static const String _alarmIdsKey = 'alarm_ids';

  // メモリ上のデータ
  final Map<String, Alarm> _alarms = {};
  final List<String> _alarmIds = [];
  bool _isInitialized = false;

  /// 初期化（アプリ起動時に一度だけ呼ぶ）
  Future<void> initialize() async {
    if (_isInitialized) return;

    final prefs = await SharedPreferences.getInstance();

    // アラームを読み込み
    final alarmsJson = prefs.getString(_alarmsKey);
    if (alarmsJson != null) {
      try {
        final Map<String, dynamic> map = jsonDecode(alarmsJson);
        _alarms.clear();
        map.forEach((key, value) {
          _alarms[key] = Alarm.fromJson(value);
        });
      } catch (e) {
        print('Error loading alarms: $e');
      }
    }

    // アラームの順序を読み込み
    final alarmIds = prefs.getStringList(_alarmIdsKey) ?? [];
    _alarmIds.clear();
    _alarmIds.addAll(alarmIds);

    _isInitialized = true;
  }

  // 変更フラグ
  bool _hasChanges = false;

  /// 変更があったかチェック（リセットしない）
  bool hasChanges() {
    return _hasChanges;
  }

  /// フラグをリセット
  void resetChanges() {
    _hasChanges = false;
  }

  /// SharedPreferencesに保存
  void _save() {
    _hasChanges = true;
    SharedPreferences.getInstance().then((prefs) {
      // アラームを保存
      final map = _alarms.map((key, value) => MapEntry(key, value.toJson()));
      prefs.setString(_alarmsKey, jsonEncode(map));

      // 順序を保存
      prefs.setStringList(_alarmIdsKey, _alarmIds);
    });
  }

  /// アラーム一覧（作成日時の新しい順）
  List<Alarm> get alarms {
    final list = _alarmIds
        .where((id) => _alarms.containsKey(id))
        .map((id) => _alarms[id]!)
        .toList();

    // 作成日時の新しい順にソート
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// 有効なアラーム一覧
  List<Alarm> get enabledAlarms {
    return alarms.where((alarm) => alarm.enabled).toList();
  }

  /// 期限切れアラーム一覧
  List<Alarm> get pastAlarms {
    return alarms.where((alarm) => alarm.isPast).toList();
  }

  /// 今後のアラーム一覧（有効かつ未来）
  List<Alarm> get upcomingAlarms {
    return alarms
        .where((alarm) => alarm.enabled && !alarm.isPast)
        .toList()
      ..sort((a, b) => a.triggerTimeMillis.compareTo(b.triggerTimeMillis));
  }

  /// 特定のアラームを取得
  Alarm? getAlarm(String alarmId) {
    return _alarms[alarmId];
  }

  /// アラームを追加
  void addAlarm(Alarm alarm) {
    _alarms[alarm.id] = alarm;

    if (!_alarmIds.contains(alarm.id)) {
      _alarmIds.add(alarm.id);
    }

    _save();
  }

  /// アラームを更新
  void updateAlarm(Alarm alarm) {
    _alarms[alarm.id] = alarm;
    _save();
  }

  /// アラームを削除
  void deleteAlarm(String alarmId) {
    _alarms.remove(alarmId);
    _alarmIds.remove(alarmId);
    _save();
  }

  /// アラームの有効/無効を切り替え
  void toggleAlarm(String alarmId) {
    final alarm = _alarms[alarmId];
    if (alarm != null) {
      _alarms[alarmId] = alarm.copyWith(enabled: !alarm.enabled);
      _save();
    }
  }

  /// 現在のお気に入りからアラームを作成するヘルパー
  Alarm createAlarmFromCurrentFavorites({
    required String name,
    required int triggerTimeMillis,
  }) {
    final favoriteService = FavoriteService.instance;
    final locations = favoriteService.favorites; // スナップショット

    return Alarm(
      id: 'alarm_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      triggerTimeMillis: triggerTimeMillis,
      locations: locations,
    );
  }
}