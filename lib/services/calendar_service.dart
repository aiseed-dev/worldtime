// lib/services/calendar_service.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:device_calendar_plus/device_calendar_plus.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as gcal;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reminder.dart';

/// カレンダータイプ
enum CalendarType {
  device, // デバイスのローカルカレンダー
  google, // Googleカレンダー
}

/// カレンダー連携サービス
/// ユーザーがデバイスカレンダーまたはGoogleカレンダーを選択可能
class CalendarService {
  static final CalendarService instance = CalendarService._();
  CalendarService._();

  static const String _prefKeyCalendarType = 'calendar_type';

  // 現在のカレンダータイプ
  CalendarType _currentType = CalendarType.device;
  CalendarType get currentType => _currentType;

  // プラットフォーム判定（デスクトップではデバイスカレンダー非対応）
  static bool get _supportsDeviceCalendar {
    if (kIsWeb) return false;
    return Platform.isIOS || Platform.isAndroid;
  }

  // 各サービス
  final _DeviceCalendarService _deviceService = _DeviceCalendarService();
  final _GoogleCalendarService _googleService = _GoogleCalendarService();

  /// 保存されたカレンダータイプを読み込み
  Future<void> loadSavedType() async {
    final prefs = await SharedPreferences.getInstance();
    final savedType = prefs.getString(_prefKeyCalendarType);
    if (savedType == 'google') {
      _currentType = CalendarType.google;
    } else if (savedType == 'device' && _supportsDeviceCalendar) {
      _currentType = CalendarType.device;
    } else if (!_supportsDeviceCalendar) {
      // デスクトップ/WebではGoogleのみ
      _currentType = CalendarType.google;
    }
  }

  /// カレンダータイプを設定
  Future<void> setCalendarType(CalendarType type) async {
    // デバイスカレンダー非対応プラットフォームではGoogleのみ
    if (type == CalendarType.device && !_supportsDeviceCalendar) {
      return;
    }
    _currentType = type;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKeyCalendarType,
      type == CalendarType.google ? 'google' : 'device',
    );
  }

  /// 利用可能なカレンダータイプ
  List<CalendarType> get availableTypes {
    if (_supportsDeviceCalendar) {
      return [CalendarType.device, CalendarType.google];
    }
    return [CalendarType.google];
  }

  /// 初期化
  Future<bool> initialize() async {
    await loadSavedType();
    if (_currentType == CalendarType.google) {
      return _googleService.signInSilently();
    } else {
      return _deviceService.initialize();
    }
  }

  /// 権限/サインイン状態
  bool get hasPermission {
    if (_currentType == CalendarType.google) {
      return _googleService.isSignedIn;
    } else {
      return _deviceService.hasPermission;
    }
  }

  /// サインイン状態（互換性のため）
  bool get isSignedIn => hasPermission;

  /// カレンダー一覧を取得
  Future<List<CalendarInfo>> getCalendars() async {
    if (_currentType == CalendarType.google) {
      return _googleService.getCalendars();
    } else {
      return _deviceService.getCalendars();
    }
  }

  /// リマインダーをカレンダーに追加
  Future<bool> addReminderToCalendar({
    required Reminder reminder,
    String? calendarId,
    int durationMinutes = 60,
  }) async {
    if (_currentType == CalendarType.google) {
      return _googleService.addReminderToCalendar(
        reminder: reminder,
        calendarId: calendarId,
        durationMinutes: durationMinutes,
      );
    } else {
      return _deviceService.addReminderToCalendar(
        reminder: reminder,
        calendarId: calendarId,
        durationMinutes: durationMinutes,
      );
    }
  }

  /// サインイン/権限リクエスト
  Future<bool> signIn() async {
    if (_currentType == CalendarType.google) {
      return _googleService.signIn();
    } else {
      return _deviceService.initialize();
    }
  }

  /// サイレントサインイン
  Future<bool> signInSilently() async {
    return initialize();
  }

  /// サインアウト
  Future<void> signOut() async {
    if (_currentType == CalendarType.google) {
      await _googleService.signOut();
    }
  }
}

/// カレンダー情報
class CalendarInfo {
  final String id;
  final String name;
  final bool isPrimary;

  CalendarInfo({required this.id, required this.name, this.isPrimary = false});
}

// ============================================================
// デバイスカレンダーサービス（iOS/Android用）
// ============================================================
class _DeviceCalendarService {
  final DeviceCalendar _deviceCalendar = DeviceCalendar.instance;
  bool _isInitialized = false;
  bool _hasPermission = false;

  bool get hasPermission => _hasPermission;

  Future<bool> initialize() async {
    if (_isInitialized) return _hasPermission;

    try {
      var status = await _deviceCalendar.hasPermissions();
      if (status != CalendarPermissionStatus.granted) {
        status = await _deviceCalendar.requestPermissions();
      }
      _hasPermission = status == CalendarPermissionStatus.granted;
      _isInitialized = true;
      return _hasPermission;
    } catch (e) {
      debugPrint('Calendar permission error: $e');
      _isInitialized = true;
      _hasPermission = false;
      return false;
    }
  }

  Future<List<CalendarInfo>> getCalendars() async {
    if (!_hasPermission) {
      final granted = await initialize();
      if (!granted) return [];
    }

    try {
      final calendars = await _deviceCalendar.listCalendars();
      return calendars
          .where((c) => !c.readOnly)
          .map(
            (c) => CalendarInfo(id: c.id, name: c.name, isPrimary: c.isPrimary),
          )
          .toList();
    } catch (e) {
      debugPrint('Get calendars error: $e');
      return [];
    }
  }

  Future<bool> addReminderToCalendar({
    required Reminder reminder,
    String? calendarId,
    int durationMinutes = 60,
  }) async {
    if (!_hasPermission) {
      final granted = await initialize();
      if (!granted) return false;
    }

    try {
      String targetCalendarId = calendarId ?? '';
      if (targetCalendarId.isEmpty) {
        final calendars = await getCalendars();
        if (calendars.isEmpty) {
          debugPrint('No writable calendars found');
          return false;
        }
        final defaultCal = calendars.firstWhere(
          (c) => c.isPrimary,
          orElse: () => calendars.first,
        );
        targetCalendarId = defaultCal.id;
      }

      final startTime = DateTime.fromMillisecondsSinceEpoch(
        reminder.eventTimeMillis,
      );
      final endTime = startTime.add(Duration(minutes: durationMinutes));

      final eventId = await _deviceCalendar.createEvent(
        calendarId: targetCalendarId,
        title: reminder.name,
        description: _buildDescription(reminder),
        startDate: startTime,
        endDate: endTime,
        timeZone: reminder.timezones.isNotEmpty
            ? reminder.timezones.first
            : null,
      );

      debugPrint('Event created: $eventId');
      return true;
    } catch (e) {
      debugPrint('Add event error: $e');
      return false;
    }
  }

  String _buildDescription(Reminder reminder) {
    final buffer = StringBuffer();
    if (reminder.memo != null && reminder.memo!.isNotEmpty) {
      buffer.writeln(reminder.memo);
      buffer.writeln();
    }
    buffer.writeln('【関連地点】');
    for (int i = 0; i < reminder.locationNamesJa.length; i++) {
      buffer.writeln(
        '・${reminder.locationNamesJa[i]} (${reminder.timezones[i]})',
      );
    }
    buffer.writeln();
    buffer.writeln('※ 世界時計アプリから追加');
    return buffer.toString();
  }
}

// ============================================================
// Googleカレンダーサービス
// ============================================================
class _GoogleCalendarService {
  GoogleSignIn? _googleSignIn;
  gcal.CalendarApi? _calendarApi;
  bool _isInitialized = false;

  bool get isSignedIn => _googleSignIn?.currentUser != null;

  Future<void> _initialize() async {
    if (_isInitialized) return;
    _googleSignIn = GoogleSignIn(
      scopes: [gcal.CalendarApi.calendarEventsScope],
    );
    _isInitialized = true;
  }

  Future<bool> signIn() async {
    await _initialize();

    try {
      final account = await _googleSignIn?.signIn();
      if (account == null) return false;

      final httpClient = await _googleSignIn?.authenticatedClient();
      if (httpClient == null) return false;

      _calendarApi = gcal.CalendarApi(httpClient);
      return true;
    } catch (e) {
      debugPrint('Google Sign-In error: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn?.signOut();
    _calendarApi = null;
  }

  Future<bool> signInSilently() async {
    await _initialize();

    try {
      final account = await _googleSignIn?.signInSilently();
      if (account == null) return false;

      final httpClient = await _googleSignIn?.authenticatedClient();
      if (httpClient == null) return false;

      _calendarApi = gcal.CalendarApi(httpClient);
      return true;
    } catch (e) {
      debugPrint('Silent sign-in error: $e');
      return false;
    }
  }

  Future<List<CalendarInfo>> getCalendars() async {
    if (_calendarApi == null) return [];

    try {
      final calendarList = await _calendarApi!.calendarList.list();
      return calendarList.items
              ?.map(
                (c) => CalendarInfo(
                  id: c.id ?? '',
                  name: c.summary ?? 'Unknown',
                  isPrimary: c.primary ?? false,
                ),
              )
              .toList() ??
          [];
    } catch (e) {
      debugPrint('Get calendars error: $e');
      return [];
    }
  }

  Future<bool> addReminderToCalendar({
    required Reminder reminder,
    String? calendarId,
    int durationMinutes = 60,
  }) async {
    if (_calendarApi == null) return false;

    try {
      final event = gcal.Event()
        ..summary = reminder.name
        ..description = _buildDescription(reminder)
        ..start = gcal.EventDateTime()
        ..end = gcal.EventDateTime();

      final startTime = DateTime.fromMillisecondsSinceEpoch(
        reminder.eventTimeMillis,
      );
      final endTime = startTime.add(Duration(minutes: durationMinutes));

      event.start!.dateTime = startTime;
      event.end!.dateTime = endTime;

      if (reminder.timezones.isNotEmpty) {
        event.start!.timeZone = reminder.timezones.first;
        event.end!.timeZone = reminder.timezones.first;
      }

      await _calendarApi!.events.insert(event, calendarId ?? 'primary');
      return true;
    } catch (e) {
      debugPrint('Add event error: $e');
      return false;
    }
  }

  String _buildDescription(Reminder reminder) {
    final buffer = StringBuffer();
    if (reminder.memo != null && reminder.memo!.isNotEmpty) {
      buffer.writeln(reminder.memo);
      buffer.writeln();
    }
    buffer.writeln('【関連地点】');
    for (int i = 0; i < reminder.locationNamesJa.length; i++) {
      buffer.writeln(
        '・${reminder.locationNamesJa[i]} (${reminder.timezones[i]})',
      );
    }
    buffer.writeln();
    buffer.writeln('※ 世界時計アプリから追加');
    return buffer.toString();
  }
}
