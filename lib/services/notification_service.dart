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
      // Android設定
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS設定
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      // macOS設定
      const macOSSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      // Linux設定
      const linuxSettings = LinuxInitializationSettings(
        defaultActionName: 'Open notification',
      );

      // Windows設定
      const windowsSettings = WindowsInitializationSettings(
        appName: 'World Clock',
        appUserModelId: 'com.worldclock.app',
        guid: 'a8c44d19-8f3f-4d73-9e67-a1e9c4a2b3d4', // アプリ固有のGUID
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

      // 通知権限をリクエスト（iOSとAndroid 13+で必要）
      if (Platform.isIOS || Platform.isAndroid || Platform.isMacOS) {
        await _requestPermissions();
      }

      _isInitialized = true;
      debugPrint('NotificationService initialized');
    } catch (e) {
      debugPrint('Error initializing NotificationService: $e');
      rethrow;
    }
  }

  /// 通知権限をリクエスト
  Future<void> _requestPermissions() async {
    if (Platform.isIOS) {
      await _notifications
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    } else if (Platform.isMacOS) {
      await _notifications
          .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    } else if (Platform.isAndroid) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      // Android 13+ (API 33+) の場合
      await androidPlugin?.requestNotificationsPermission();
    }
  }

  /// 通知がタップされた時の処理
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // TODO: リマインダー詳細画面を開く
    // payloadにはeventTimeMillisが入っている想定
  }

  /// リマインダーの通知をスケジュール
  Future<void> scheduleReminderNotifications(Reminder reminder) async {
    if (!_isInitialized) {
      await initialize();
    }

    // 既存の通知をキャンセル
    await cancelReminderNotifications(reminder.eventTimeMillis);

    // 各通知タイミングでスケジュール
    for (int i = 0; i < reminder.notifyBeforeMillis.length; i++) {
      final beforeMillis = reminder.notifyBeforeMillis[i];
      final notifyTime = reminder.eventTimeMillis - beforeMillis;

      // 過去の時刻はスキップ
      if (notifyTime < DateTime.now().millisecondsSinceEpoch) {
        continue;
      }

      final notificationId = _generateNotificationId(
        reminder.eventTimeMillis,
        beforeMillis,
      );

      await _scheduleNotification(
        id: notificationId,
        title: reminder.name,
        body: _buildNotificationBody(reminder, beforeMillis),
        scheduledTime: DateTime.fromMillisecondsSinceEpoch(notifyTime),
        payload: reminder.eventTimeMillis.toString(),
      );
    }

    debugPrint('Scheduled ${reminder.notifyBeforeMillis.length} notifications for: ${reminder.name}');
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

    // 最初の場所の時刻を表示
    if (reminder.locations.isNotEmpty) {
      final location = reminder.locations.first;
      try {
        final tzLocation = tz.getLocation(location.timezone);
        final tzTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
          tzLocation,
          reminder.eventTimeMillis,
        );
        final timeStr = '${tzTime.hour.toString().padLeft(2, '0')}:${tzTime.minute.toString().padLeft(2, '0')}';
        return '$timeText • ${location.name} $timeStr';
      } catch (e) {
        // エラーの場合はシンプルな表示
        return timeText;
      }
    }

    return timeText;
  }

  /// 通知IDを生成（eventTimeMillisとbeforeMillisから一意なIDを作成）
  int _generateNotificationId(int eventTimeMillis, int beforeMillis) {
    // 32ビット整数の範囲内で一意なIDを生成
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
    // Android通知詳細
    const androidDetails = AndroidNotificationDetails(
      'reminder_channel',
      'リマインダー',
      channelDescription: 'リマインダーの通知',
      importance: Importance.high,
      priority: Priority.high,
      ticker: 'リマインダー',
    );

    // iOS通知詳細
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    // macOS通知詳細
    const macOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    // Windows通知詳細
    const windowsDetails = WindowsNotificationDetails();

    // タイムゾーン対応の日時に変換
    final tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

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
        iosDetails,
        payload: payload,
      );
    } else if (Platform.isMacOS) {
      await _notifications
          .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>()
          ?.zonedSchedule(
        id,
        title,
        body,
        tzScheduledTime,
        macOSDetails,
        payload: payload,
      );
    } else if (Platform.isWindows) {
      await _notifications
          .resolvePlatformSpecificImplementation<
          FlutterLocalNotificationsWindows>()
          ?.zonedSchedule(
        id,
        title,
        body,
        tzScheduledTime,
        windowsDetails,
        payload: payload,
      );
    } else if (Platform.isLinux) {
      // Linux はスケジュール通知をサポートしていないため、即座に表示するか警告を出す
      debugPrint('Warning: Linux does not support scheduled notifications. '
          'Notification will not be shown.');
      // 即座に通知を表示する場合（オプション）
      // const linuxDetails = LinuxNotificationDetails();
      // await _notifications.show(id, title, body,
      //     const NotificationDetails(linux: linuxDetails), payload: payload);
    } else {
      debugPrint('Platform not supported for scheduled notifications');
    }
  }

  /// リマインダーの全通知をキャンセル
  Future<void> cancelReminderNotifications(int eventTimeMillis) async {
    // すべての通知タイミングのIDを計算してキャンセル
    final possibleBeforeMillis = [
      10 * 60 * 1000,      // 10分
      30 * 60 * 1000,      // 30分
      60 * 60 * 1000,      // 1時間
      3 * 60 * 60 * 1000,  // 3時間
      24 * 60 * 60 * 1000, // 1日
      7 * 24 * 60 * 60 * 1000, // 1週間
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
      // すべての通知をキャンセル
      await cancelAllNotifications();

      // すべてのリマインダーを取得
      final reminders = await ReminderService.instance.getAllReminders();

      // 未来のリマインダーのみスケジュール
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

  /// 保留中の通知を取得（デバッグ用）
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}