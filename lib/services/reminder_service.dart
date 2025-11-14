// lib/services/reminder_service.dart
import 'package:flutter/foundation.dart';
import '../models/reminder.dart';
import '../models/favorite_data.dart';
import '../services/database_helper.dart';
import '../services/favorite_service.dart';
import '../services/notification_service.dart';

/// リマインダー管理サービス（データベースベース）
class ReminderService {
  // シングルトンパターン
  static final ReminderService instance = ReminderService._internal();

  ReminderService._internal();

  factory ReminderService() => instance;

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final NotificationService _notificationService = NotificationService.instance;
  bool _isInitialized = false;

  /// 初期化（アプリ起動時に一度だけ呼ぶ）
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // データベースの初期化を確認
      await _dbHelper.database;

      // 通知サービスの初期化
      await _notificationService.initialize();

      // すべての通知を再スケジュール
      await _notificationService.rescheduleAllNotifications();

      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing ReminderService: $e');
      rethrow;
    }
  }

  /// リマインダーを追加（同じ時刻の場合は自動調整）
  Future<int> addReminder(Reminder reminder) async {
    final eventTime = await _dbHelper.insertReminder(reminder);

    // 通知をスケジュール（エラーでもロールバックしない）
    if (reminder.notifyBeforeMillis.isNotEmpty) {
      try {
        final actualReminder = await getReminder(eventTime);
        if (actualReminder != null && actualReminder.notifyBeforeMillis.isNotEmpty) {
          await _notificationService.scheduleReminderNotifications(actualReminder);
        }
      } catch (e) {
        // 通知のスケジュールに失敗してもリマインダーは保存する
        debugPrint('Warning: Failed to schedule notifications: $e');
        // エラーは投げない（通知なしでリマインダーは保存される）
      }
    }

    return eventTime;
  }

  /// リマインダーを更新（削除して新規作成）
  Future<int> updateReminder(int oldEventTimeMillis, Reminder newReminder) async {
    // 古い通知をキャンセル
    await _notificationService.cancelReminderNotifications(oldEventTimeMillis);

    // データベース更新
    final newEventTime = await _dbHelper.updateReminder(oldEventTimeMillis, newReminder);

    // 新しい通知をスケジュール（エラーでもロールバックしない）
    if (newReminder.notifyBeforeMillis.isNotEmpty) {
      try {
        final actualReminder = await getReminder(newEventTime);
        if (actualReminder != null && actualReminder.notifyBeforeMillis.isNotEmpty) {
          await _notificationService.scheduleReminderNotifications(actualReminder);
        }
      } catch (e) {
        // 通知のスケジュールに失敗してもリマインダーは保存する
        debugPrint('Warning: Failed to schedule notifications for updated reminder: $e');
        // エラーは投げない（通知なしでリマインダーは保存される）
      }
    }

    return newEventTime;
  }

  /// リマインダーを削除
  Future<void> deleteReminder(int eventTimeMillis) async {
    // 通知をキャンセル
    await _notificationService.cancelReminderNotifications(eventTimeMillis);

    // データベースから削除
    await _dbHelper.deleteReminder(eventTimeMillis);
  }

  /// 特定のリマインダーを取得
  Future<Reminder?> getReminder(int eventTimeMillis) async {
    return await _dbHelper.getReminder(eventTimeMillis);
  }

  /// 全リマインダーを取得（時系列順）
  Future<List<Reminder>> getAllReminders({bool ascending = true}) async {
    return await _dbHelper.getAllReminders(ascending: ascending);
  }

  /// 今後のリマインダー一覧（未来のみ）
  Future<List<Reminder>> getUpcomingReminders() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final allReminders = await getAllReminders(ascending: true);
    return allReminders.where((r) => r.eventTimeMillis >= now).toList();
  }

  /// 過去のリマインダー一覧
  Future<List<Reminder>> getPastReminders() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final allReminders = await getAllReminders(ascending: false);
    return allReminders.where((r) => r.eventTimeMillis < now).toList();
  }

  /// 期間指定でリマインダーを取得
  Future<List<Reminder>> getRemindersByRange({
    required DateTime start,
    required DateTime end,
  }) async {
    return await _dbHelper.getRemindersByRange(
      startMillis: start.millisecondsSinceEpoch,
      endMillis: end.millisecondsSinceEpoch,
    );
  }

  /// 今日のリマインダーを取得
  Future<List<Reminder>> getTodayReminders() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return await getRemindersByRange(
      start: startOfDay,
      end: endOfDay,
    );
  }

  /// 今週のリマインダーを取得
  Future<List<Reminder>> getThisWeekReminders() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekMidnight = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endOfWeek = startOfWeekMidnight.add(const Duration(days: 7));

    return await getRemindersByRange(
      start: startOfWeekMidnight,
      end: endOfWeek,
    );
  }

  /// 通知すべきリマインダーを取得（通知システム用）
  Future<List<Map<String, dynamic>>> getPendingNotifications() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return await _dbHelper.getPendingNotifications(now);
  }

  /// 現在のお気に入りからリマインダーを作成するヘルパー
  Reminder createReminderFromCurrentFavorites({
    required String name,
    required int eventTimeMillis,
    String? memo,
    List<int> notifyBeforeMillis = const [],
  }) {
    final favoriteService = FavoriteService.instance;
    final locations = favoriteService.favorites; // スナップショット

    return Reminder(
      eventTimeMillis: eventTimeMillis,
      name: name,
      memo: memo,
      locations: locations,
      notifyBeforeMillis: notifyBeforeMillis,
    );
  }

  /// 選択したお気に入りからリマインダーを作成するヘルパー
  Reminder createReminderFromSelectedFavorites({
    required String name,
    required int eventTimeMillis,
    required List<String> selectedFavoriteIds,
    String? memo,
    List<int> notifyBeforeMillis = const [],
  }) {
    final favoriteService = FavoriteService.instance;
    final locations = selectedFavoriteIds
        .map((id) => favoriteService.getFavorite(id))
        .whereType<FavoriteData>()
        .toList();

    return Reminder(
      eventTimeMillis: eventTimeMillis,
      name: name,
      memo: memo,
      locations: locations,
      notifyBeforeMillis: notifyBeforeMillis,
    );
  }

  /// データベースをクリア（デバッグ用）
  Future<void> clearAllReminders() async {
    await _notificationService.cancelAllNotifications();
    await _dbHelper.clearDatabase();
  }
}