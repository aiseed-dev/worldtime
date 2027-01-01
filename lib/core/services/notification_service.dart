// lib/services/notification_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'dart:io';

/// 通知管理サービス
class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  NotificationService._internal();

  factory NotificationService() => instance;

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Webは flutter_local_notifications 未サポート
  bool get _isSupported => !kIsWeb;

  /// 初期化
  Future<void> initialize() async {
    if (_isInitialized) return;

    if (!_isSupported) {
      debugPrint('NotificationService: web is not supported');
      _isInitialized = true;
      return;
    }

    try {
      // 色つきのアプリのアイコンを使うと、ステータスバーでは白く塗りつぶされる
      const androidSettings = AndroidInitializationSettings('ic_notification');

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
        settings: initSettings,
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
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  /// 通知権限をリクエスト
  Future<bool> requestPermissions() async {
    if (!_isSupported) return false;
    try {
      if (Platform.isIOS) {
        final bool? result = await _notifications
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
        return result ?? false;
      } else if (Platform.isMacOS) {
        final bool? result = await _notifications
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
        return result ?? false;
      } else if (Platform.isAndroid) {
        final bool? grantedNotificationPermission = await _notifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();

        if (grantedNotificationPermission != true) {
          debugPrint('Notification permission denied');
          return false;
        }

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
    // TODO: リマインダー詳細画面を開く
  }

  /// リマインダーの通知をスケジュール（単一通知）
  Future<void> scheduleReminderNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledTime,
    String? payload,
  }) async {
    if (!_isSupported) return;
    if (!_isInitialized) {
      await initialize();
    }

    // 過去の時刻はスキップ
    if (scheduledTime.isBefore(tz.TZDateTime.now(scheduledTime.location))) {
      debugPrint('Skipping past notification time: $scheduledTime');
      return;
    }

    // 権限をチェック
    final hasPermission = await checkPermissions();
    if (!hasPermission) {
      debugPrint(
        'Notification permission not granted. Skipping notification scheduling.',
      );
      return;
    }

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

      if (Platform.isLinux) {
        debugPrint('Warning: Linux does not support scheduled notifications.');
        return;
      }

      await _notifications.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledTime,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );

      debugPrint('Scheduled notification $id for $scheduledTime');
    } catch (e) {
      debugPrint('Error scheduling notification $id: $e');
      rethrow;
    }
  }

  /// リマインダーの通知をキャンセル（事前通知・予備通知も含む）
  Future<void> cancelReminderNotifications(int reminderId) async {
    if (!_isSupported) return;
    await _notifications.cancel(id: reminderId);
    // 事前通知（+1000000）と予備通知（+2000000）もキャンセル
    await _notifications.cancel(id: reminderId + 1000000);
    await _notifications.cancel(id: reminderId + 2000000);
    debugPrint('Cancelled notifications for reminder $reminderId');
  }

  /// すべての通知をキャンセル
  Future<void> cancelAllNotifications() async {
    if (!_isSupported) return;
    await _notifications.cancelAll();
    debugPrint('Cancelled all notifications');
  }

  /// 通知権限があるかチェック
  Future<bool> checkPermissions() async {
    if (!_isSupported) return false;
    if (Platform.isAndroid) {
      final bool? areEnabled = await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.areNotificationsEnabled();
      return areEnabled ?? false;
    } else if (Platform.isIOS) {
      final plugin = _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();

      if (plugin == null) return false;

      final permissions = await plugin.checkPermissions();
      return permissions?.isEnabled ?? false;
    } else if (Platform.isMacOS) {
      final plugin = _notifications
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >();

      if (plugin == null) return false;

      final permissions = await plugin.checkPermissions();
      return permissions?.isEnabled ?? false;
    }
    return true;
  }

  /// 保留中の通知を取得（デバッグ用）
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_isSupported) return [];
    return await _notifications.pendingNotificationRequests();
  }
}
