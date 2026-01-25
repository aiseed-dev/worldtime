// lib/services/calendar_service.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:device_calendar_plus/device_calendar_plus.dart';
import 'package:timezone/timezone.dart' as timezone;
import '../models/reminder.dart';

/// デバイスカレンダー連携サービス（iOS/Android専用）
class CalendarService {
  static final CalendarService instance = CalendarService._();
  CalendarService._();

  final DeviceCalendar _deviceCalendar = DeviceCalendar.instance;
  bool _isInitialized = false;
  bool _hasPermission = false;

  /// デバイスカレンダーが利用可能かどうか
  static bool get isSupported {
    if (kIsWeb) return false;
    return Platform.isIOS || Platform.isAndroid;
  }

  /// 権限があるか
  bool get hasPermission => _hasPermission;

  /// 初期化（権限リクエスト）
  Future<bool> initialize() async {
    if (!isSupported) return false;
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

  /// カレンダー一覧を取得
  Future<List<CalendarInfo>> getCalendars() async {
    if (!isSupported) return [];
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

  /// リマインダーをカレンダーに追加
  Future<bool> addReminderToCalendar({
    required Reminder reminder,
    String? calendarId,
    int durationMinutes = 60,
  }) async {
    if (!isSupported) return false;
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

    // 各都市の時間を表示
    final eventTime = DateTime.fromMillisecondsSinceEpoch(
      reminder.eventTimeMillis,
    );
    for (int i = 0; i < reminder.locationNamesJa.length; i++) {
      try {
        final tz = timezone.getLocation(reminder.timezones[i]);
        final localTime = timezone.TZDateTime.from(eventTime, tz);
        final timeStr =
            '${localTime.month}/${localTime.day} ${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
        buffer.writeln('${reminder.locationNamesJa[i]}: $timeStr');
      } catch (e) {
        buffer.writeln(
          '${reminder.locationNamesJa[i]}: ${reminder.timezones[i]}',
        );
      }
    }
    buffer.writeln();
    buffer.writeln('※ 世界時計アプリから追加');
    return buffer.toString();
  }
}

/// カレンダー情報
class CalendarInfo {
  final String id;
  final String name;
  final bool isPrimary;

  CalendarInfo({required this.id, required this.name, this.isPrimary = false});
}
