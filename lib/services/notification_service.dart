// lib/services/notification_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'dart:io';
import '../models/reminder.dart';
import '../services/reminder_service.dart';

/// 通知管理サービス
class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  NotificationService._internal();

  factory NotificationService() => instance;

  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// 初期化
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      const androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const macOSSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const linuxSettings = LinuxInitializationSettings(
        defaultActionName: 'Open notification',
      );

      const windowsSettings = WindowsInitializationSettings(
        appName: 'World Clock',
        appUserModelId: 'com.worldclock.app',
        guid: 'a8c44d19-8f3f-4d73-9e67-a1e9c4a2b3d4',
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
        macOS: macOSSettings,
        linux: linuxSettings,
        windows: windowsSettings,
      );

      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Android通知チャンネルを作成
      if (Platform.isAndroid) {
        await _createAndroidNotificationChannel();
      }

      _isInitialized = true;
      debugPrint('NotificationService initialized');
    } catch (e) {
      debugPrint('Error initializing NotificationService: $e');
      rethrow;
    }
  }

  /// Android通知チャンネルを作成
  Future<void> _createAndroidNotificationChannel() async {
    const channel = AndroidNotificationChannel(
      'reminder_channel',
      'リマインダー',
      description: 'リマインダーの通知を表示します',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    debugPrint('Android notification channel created');
  }

  /// 通知権限をリクエスト
  Future<bool> requestPermissions() async {
    try {
      if (Platform.isIOS) {
        final bool? result = await _notifications
            .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return result ?? false;
      } else if (Platform.isMacOS) {
        final bool? result = await _notifications
            .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return result ?? false;
      } else if (Platform.isAndroid) {
        final bool? grantedNotificationPermission = await _notifications
            .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();

        if (grantedNotificationPermission != true) {
          debugPrint('Notification permission denied');
          return false;
        }

        // 正確なアラーム権限をリクエスト
        await _notifications
            .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
            ?.requestExactAlarmsPermission();

        return grantedNotificationPermission ?? false;
      }
      return true;
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
      return false;
    }
  }

  /// 通知がタップされた時の処理
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// リマインダーの通知をスケジュール
  Future<void> scheduleReminderNotifications(Reminder reminder) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (reminder.notifyBeforeMillis.isEmpty) {
      debugPrint('No notifications to schedule for: ${reminder.name}');
      return;
    }

    final hasPermission = await checkPermissions();
    if (!hasPermission) {
      debugPrint(
          'Notification permission not granted. Skipping notification scheduling.');
      return;
    }

    await cancelReminderNotifications(reminder.eventTimeMillis);

    int successCount = 0;
    int errorCount = 0;

    for (int i = 0; i < reminder.notifyBeforeMillis.length; i++) {
      final beforeMillis = reminder.notifyBeforeMillis[i];
      final notifyTime = reminder.eventTimeMillis - beforeMillis;

      if (notifyTime < DateTime.now().millisecondsSinceEpoch) {
        debugPrint('Skipping past notification time: $notifyTime');
        continue;
      }

      final notificationId = _generateNotificationId(
        reminder.eventTimeMillis,
        beforeMillis,
      );

      try {
        await _scheduleNotification(
          id: notificationId,
          title: reminder.name,
          body: _buildNotificationBody(reminder, beforeMillis),
          scheduledTime: DateTime.fromMillisecondsSinceEpoch(notifyTime),
          payload: reminder.eventTimeMillis.toString(),
        );
        successCount++;
      } catch (e) {
        errorCount++;
        debugPrint('Error scheduling notification $notificationId: $e');
        if (i == 0) {
          rethrow;
        }
      }
    }

    if (errorCount > 0) {
      debugPrint(
          'Scheduled $successCount notifications, $errorCount failed for: ${reminder.name}');
    } else {
      debugPrint('Scheduled $successCount notifications for: ${reminder.name}');
    }

    if (successCount == 0 && reminder.notifyBeforeMillis.isNotEmpty) {
      throw Exception('Failed to schedule any notifications');
    }
  }

  /// 通知本文を作成
  String _buildNotificationBody(Reminder reminder, int beforeMillis) {
    final minutes = beforeMillis ~/ (60 * 1000);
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

    if (reminder.locations.isNotEmpty) {
      final location = reminder.locations.first;
      try {
        final tzLocation = tz.getLocation(location.timezone);
        final tzTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
          tzLocation,
          reminder.eventTimeMillis,
        );
        final timeStr =
            '${tzTime.hour.toString().padLeft(2, '0')}:${tzTime.minute.toString().padLeft(2, '0')}';
        return '$timeText • ${location.name} $timeStr';
      } catch (e) {
        return timeText;
      }
    }

    return timeText;
  }

  /// 通知IDを生成
  int _generateNotificationId(int eventTimeMillis, int beforeMillis) {
    final combined = '$eventTimeMillis-$beforeMillis';
    return combined.hashCode.abs() % 2147483647;
  }

  /// 通知をスケジュール
  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    try {
      const notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'reminder_channel',
          'リマインダー',
          channelDescription: 'リマインダーの通知',
          importance: Importance.high,
          priority: Priority.high,
          ticker: 'リマインダー',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
        macOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
        windows: WindowsNotificationDetails(),
      );

      final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

      if (Platform.isLinux) {
        debugPrint(
            'Warning: Linux does not support scheduled notifications.');
        return;
      }

    // プラットフォームごとにzonedScheduleを呼び出し
    // 注意: LinuxはzonedScheduleをサポートしていないため除外
    if (Platform.isAndroid) {
      await _notifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()!
          .zonedSchedule(
        id,
        title,
        body,
        tzScheduledTime,
        androidDetails,
        // リマインダーなので正確なアラームは不要（バッテリー消耗を抑える）
        // uiMode: UIMode.Full を指定しない場合、デフォルトでバッテリーに優しいモードが使用される
        payload: payload,
      );
    } else if (Platform.isIOS) {
      await _notifications
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.zonedSchedule(
        id,
        title,
        body,
        tzScheduledTime,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );

      debugPrint('Scheduled notification $id for $tzScheduledTime');
    } catch (e) {
      debugPrint('Error scheduling notification $id: $e');
      rethrow;
    }
  }

  /// リマインダーの全通知をキャンセル
  Future<void> cancelReminderNotifications(int eventTimeMillis) async {
    final possibleBeforeMillis = [
      10 * 60 * 1000,
      30 * 60 * 1000,
      60 * 60 * 1000,
      3 * 60 * 60 * 1000,
      24 * 60 * 60 * 1000,
      7 * 24 * 60 * 60 * 1000,
    ];

    for (final beforeMillis in possibleBeforeMillis) {
      final id = _generateNotificationId(eventTimeMillis, beforeMillis);
      await _notifications.cancel(id);
    }
  }

  /// すべての通知をキャンセル
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// すべてのリマインダーの通知を再スケジュール
  Future<void> rescheduleAllNotifications() async {
    try {
      await cancelAllNotifications();

      final reminders = await ReminderService.instance.getAllReminders();

      int scheduledCount = 0;
      for (final reminder in reminders) {
        if (!reminder.isPast && reminder.notifyBeforeMillis.isNotEmpty) {
          await scheduleReminderNotifications(reminder);
          scheduledCount++;
        }
      }

      debugPrint('Rescheduled notifications for $scheduledCount reminders');
    } catch (e) {
      debugPrint('Error rescheduling notifications: $e');
    }
  }

  /// 通知権限があるかチェック
  Future<bool> checkPermissions() async {
    if (Platform.isAndroid) {
      final bool? areEnabled = await _notifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.areNotificationsEnabled();
      return areEnabled ?? false;
    }
    return true;
  }

  /// 保留中の通知を取得（デバッグ用）
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}