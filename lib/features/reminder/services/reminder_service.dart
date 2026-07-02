// lib/services/reminder_service.dart
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';
import 'package:worldtime/features/reminder/models/reminder.dart';
import 'package:worldtime/core/services/database_helper.dart';
import 'package:worldtime/core/services/notification_service.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';

/// リマインダー管理サービス（データベースベース）
class ReminderService {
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
      await _dbHelper.database;
      await _notificationService.initialize();
      await rescheduleAllNotifications();
      _isInitialized = true;
      debugPrint('ReminderService initialized');
    } catch (e) {
      debugPrint('Error initializing ReminderService: $e');
      rethrow;
    }
  }

  /// 通知権限を確認し、必要に応じてリクエスト（UIから呼び出す）
  Future<bool> ensureNotificationPermission(BuildContext context) async {
    final hasPermission = await _notificationService.checkPermissions();
    if (hasPermission) {
      return true;
    }

    if (!context.mounted) return false;

    final shouldRequest = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('通知の許可'),
        content: const Text(
          'リマインダーの通知を受け取るには、通知権限が必要です。\n'
          '通知を許可しますか？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('後で'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('許可する'),
          ),
        ],
      ),
    );

    if (shouldRequest == true) {
      final granted = await _notificationService.requestPermissions();
      if (!granted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('通知権限が拒否されました。\n設定アプリから変更できます。'),
            duration: Duration(seconds: 3),
          ),
        );
      }
      return granted;
    }

    return false;
  }

  /// リマインダーを追加
  Future<int> addReminder(Reminder reminder) async {
    final id = await _dbHelper.insertReminder(reminder);
    await rescheduleAllNotifications(); // 全体を再スケジュール
    return id;
  }

  /// リマインダーを更新
  Future<void> updateReminder(Reminder reminder) async {
    if (reminder.id == null) {
      throw ArgumentError('Reminder id cannot be null for update');
    }
    await _dbHelper.updateReminder(reminder);
    await rescheduleAllNotifications(); // 全体を再スケジ
  }

  /// リマインダーを削除
  Future<void> deleteReminder(int id) async {
    await _dbHelper.deleteReminder(id);
    await rescheduleAllNotifications(); // 全体を再スケジ
  }

  /// 特定のリマインダーを取得
  Future<Reminder?> getReminder(int id) async {
    return await _dbHelper.getReminder(id);
  }

  /// 全リマインダーを取得（時系列順）
  Future<List<Reminder>> getAllReminders({bool ascending = true}) async {
    return await _dbHelper.getAllReminders(ascending: ascending);
  }

  /// 今後のリマインダー一覧（未来のみ）
  Future<List<Reminder>> getUpcomingReminders({int? limit}) async {
    return await _dbHelper.getUpcomingReminders(limit: limit);
  }

  /// 過去のリマインダー一覧
  Future<List<Reminder>> getPastReminders({int? limit}) async {
    return await _dbHelper.getPastReminders(limit: limit);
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

    return await getRemindersByRange(start: startOfDay, end: endOfDay);
  }

  /// 今週のリマインダーを取得
  Future<List<Reminder>> getThisWeekReminders() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekMidnight = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    );
    final endOfWeek = startOfWeekMidnight.add(const Duration(days: 7));

    return await getRemindersByRange(
      start: startOfWeekMidnight,
      end: endOfWeek,
    );
  }

  /// 地点名で検索（日本語）
  Future<List<Reminder>> searchByLocationJa(String query) async {
    return await _dbHelper.searchByLocationJa(query);
  }

  /// 地点名で検索（英語）
  Future<List<Reminder>> searchByLocationEn(String query) async {
    return await _dbHelper.searchByLocationEn(query);
  }

  /// リマインダー名で検索
  Future<List<Reminder>> searchByName(String query) async {
    return await _dbHelper.searchByName(query);
  }

  /// 現在のお気に入りからリマインダーを作成するヘルパー
  Reminder createReminderFromCurrentFavorites({
    required String name,
    required int eventTimeMillis,
    String? memo,
    bool notifyOnEvent = false,
    int? notifyBeforeMillis,
    int? notifyBeforeMillis2,
  }) {
    final favoriteService = FavoriteService.instance;
    final favorites = favoriteService.favorites;

    final locationIds = <String>[];
    final locationNamesJa = <String>[];
    final locationNamesEn = <String>[];
    final timezones = <String>[];

    for (final fav in favorites) {
      locationIds.add(fav.id);
      locationNamesJa.add(fav.name);
      locationNamesEn.add(fav.nameEn ?? fav.name);
      timezones.add(fav.timezone);
    }

    return Reminder(
      eventTimeMillis: eventTimeMillis,
      name: name,
      memo: memo,
      notifyOnEvent: notifyOnEvent,
      notifyBeforeMillis: notifyBeforeMillis,
      notifyBeforeMillis2: notifyBeforeMillis2,
      locationIds: locationIds,
      locationNamesJa: locationNamesJa,
      locationNamesEn: locationNamesEn,
      timezones: timezones,
    );
  }

  /// 選択したお気に入りからリマインダーを作成するヘルパー
  Reminder createReminderFromSelectedFavorites({
    required String name,
    required int eventTimeMillis,
    required List<String> selectedFavoriteIds,
    String? memo,
    bool notifyOnEvent = false,
    int? notifyBeforeMillis,
  }) {
    final favoriteService = FavoriteService.instance;

    final locationIds = <String>[];
    final locationNamesJa = <String>[];
    final locationNamesEn = <String>[];
    final timezones = <String>[];

    for (final id in selectedFavoriteIds) {
      final fav = favoriteService.getFavorite(id);
      if (fav != null) {
        locationIds.add(fav.id);
        locationNamesJa.add(fav.name);
        locationNamesEn.add(fav.nameEn ?? fav.name);
        timezones.add(fav.timezone);
      }
    }

    return Reminder(
      eventTimeMillis: eventTimeMillis,
      name: name,
      memo: memo,
      notifyOnEvent: notifyOnEvent,
      notifyBeforeMillis: notifyBeforeMillis,
      locationIds: locationIds,
      locationNamesJa: locationNamesJa,
      locationNamesEn: locationNamesEn,
      timezones: timezones,
    );
  }

  /// 通知をスケジュール（内部用）
  Future<void> _scheduleNotifications(Reminder reminder) async {
    if (reminder.id == null || !reminder.hasNotification) return;

    final nowMillis = DateTime.now().millisecondsSinceEpoch;

    try {
      // イベント時刻の通知（notifyOnEventがtrue、または通知が「予定の時刻」=0の場合）
      if (reminder.notifyOnEvent && reminder.eventTimeMillis > nowMillis) {
        final tzEventTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
          tz.UTC,
          reminder.eventTimeMillis,
        );

        await _notificationService.scheduleReminderNotification(
          id: reminder.id!,
          title: '世界時計リマインダー',
          body: _buildEventNotificationBody(reminder),
          scheduledTime: tzEventTime,
          payload: reminder.id.toString(),
        );
      }

      // 事前通知（通知1）
      if (reminder.hasPreNotification && reminder.notifyBeforeMillis! > 0) {
        final preNotificationMillis = reminder.preNotificationTimeMillis!;
        if (preNotificationMillis > nowMillis) {
          final preNotificationId = reminder.id! + 1000000;
          final tzPreTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
            tz.UTC,
            preNotificationMillis,
          );

          await _notificationService.scheduleReminderNotification(
            id: preNotificationId,
            title: '世界時計リマインダー',
            body: _buildPreNotificationBody(reminder, isSecondary: false),
            scheduledTime: tzPreTime,
            payload: reminder.id.toString(),
          );
        }
      }

      // 事前通知（予備通知）
      if (reminder.hasPreNotification2) {
        final preNotificationMillis2 = reminder.preNotificationTimeMillis2!;
        if (preNotificationMillis2 > nowMillis) {
          final preNotificationId2 = reminder.id! + 2000000;
          final tzPreTime2 = tz.TZDateTime.fromMillisecondsSinceEpoch(
            tz.UTC,
            preNotificationMillis2,
          );

          await _notificationService.scheduleReminderNotification(
            id: preNotificationId2,
            title: '世界時計リマインダー',
            body: _buildPreNotificationBody(reminder, isSecondary: true),
            scheduledTime: tzPreTime2,
            payload: reminder.id.toString(),
          );
        }
      }
    } catch (e) {
      debugPrint(
        'Error scheduling notifications for reminder ${reminder.id}: $e',
      );
    }
  }

  /// イベント時刻通知の本文を作成
  String _buildEventNotificationBody(Reminder reminder) {
    final buffer = StringBuffer();

    // リマインダー名
    buffer.write(reminder.name);

    // 全ての地点と時間を表示
    if (reminder.locationNamesJa.isNotEmpty && reminder.timezones.isNotEmpty) {
      buffer.write('\n');
      final eventTime = DateTime.fromMillisecondsSinceEpoch(
        reminder.eventTimeMillis,
      );

      for (int i = 0; i < reminder.locationNamesJa.length; i++) {
        if (i < reminder.timezones.length) {
          try {
            final location = tz.getLocation(reminder.timezones[i]);
            final localTime = tz.TZDateTime.from(eventTime, location);
            final timeStr =
                '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
            buffer.write('${reminder.locationNamesJa[i]} $timeStr');
            if (i < reminder.locationNamesJa.length - 1) {
              buffer.write(' • ');
            }
          } catch (e) {
            buffer.write(reminder.locationNamesJa[i]);
            if (i < reminder.locationNamesJa.length - 1) {
              buffer.write(' • ');
            }
          }
        }
      }
    }

    return buffer.toString();
  }

  /// 事前通知の本文を作成
  String _buildPreNotificationBody(
    Reminder reminder, {
    bool isSecondary = false,
  }) {
    final buffer = StringBuffer();

    // リマインダー名
    buffer.write(reminder.name);

    // 事前通知時間
    final millis = isSecondary
        ? reminder.notifyBeforeMillis2
        : reminder.notifyBeforeMillis;
    if (millis != null && millis > 0) {
      final minutes = millis ~/ (60 * 1000);
      final hours = minutes ~/ 60;
      final days = hours ~/ 24;

      String timeText;
      if (days > 0) {
        timeText = '$days日前';
      } else if (hours > 0) {
        timeText = '$hours時間前';
      } else {
        timeText = '$minutes分前';
      }

      buffer.write(' ($timeText)');
    }

    // 全ての地点と時間を表示
    if (reminder.locationNamesJa.isNotEmpty && reminder.timezones.isNotEmpty) {
      buffer.write('\n');
      final eventTime = DateTime.fromMillisecondsSinceEpoch(
        reminder.eventTimeMillis,
      );

      for (int i = 0; i < reminder.locationNamesJa.length; i++) {
        if (i < reminder.timezones.length) {
          try {
            final location = tz.getLocation(reminder.timezones[i]);
            final localTime = tz.TZDateTime.from(eventTime, location);
            final timeStr =
                '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
            buffer.write('${reminder.locationNamesJa[i]} $timeStr');
            if (i < reminder.locationNamesJa.length - 1) {
              buffer.write(' • ');
            }
          } catch (e) {
            buffer.write(reminder.locationNamesJa[i]);
            if (i < reminder.locationNamesJa.length - 1) {
              buffer.write(' • ');
            }
          }
        }
      }
    }

    return buffer.toString();
  }

  /// すべての通知を再スケジュール（iOS 64件制限対応）
  Future<void> rescheduleAllNotifications() async {
    try {
      // すべての通知を削除
      await _notificationService.cancelAllNotifications();

      // 未来のリマインダーのみ取得（時系列順）
      final reminders = await getUpcomingReminders();

      int scheduledCount = 0;
      const int maxNotifications = 60; // iOS制限64件に余裕を持たせる

      for (final reminder in reminders) {
        if (!reminder.hasNotification) continue;

        // 必要な通知枠を計算
        int requiredSlots = 0;
        if (reminder.notifyOnEvent) requiredSlots++;
        if (reminder.hasPreNotification) requiredSlots++;
        if (reminder.hasPreNotification2) requiredSlots++;

        // 制限チェック
        if (scheduledCount + requiredSlots > maxNotifications) {
          debugPrint(
            'Notification limit reached: $scheduledCount/$maxNotifications',
          );
          break;
        }

        await _scheduleNotifications(reminder);
        scheduledCount += requiredSlots;
      }

      debugPrint('Scheduled $scheduledCount notifications');
    } catch (e) {
      debugPrint('Error rescheduling notifications: $e');
    }
  }

  /// リマインダー数を取得
  Future<int> getReminderCount() async {
    return await _dbHelper.getReminderCount();
  }

  /// データベースをクリア（デバッグ用）
  Future<void> clearAllReminders() async {
    await _notificationService.cancelAllNotifications();
    await _dbHelper.clearDatabase();
  }
}
