// Copyright (c) 2014, the timezone project authors. Please see the AUTHORS
// file for details. All rights reserved. Use of this source code is governed
// by a BSD-style license that can be found in the LICENSE file.

/// POSIX TZ strings, as stored in the footer of TZif version 2+ files
/// (RFC 8536 section 3.3).
///
/// The footer describes the rule in effect after the last explicit
/// transition. `zic -b fat` writes explicit transitions only up to 2037, so
/// without the footer every zone with daylight saving time stays on standard
/// time from 2038 on.
library;

/// A transition generated from a POSIX TZ rule.
class PosixTransition {
  /// Transition time in seconds since 1970-01-01 00:00:00 UTC.
  final int at;

  /// Whether the time type that starts at [at] is daylight saving time.
  final bool isDst;

  const PosixTransition(this.at, {required this.isDst});

  @override
  String toString() => 'PosixTransition($at, isDst: $isDst)';
}

/// A date rule: `Jn`, `n` or `Mm.w.d`.
class _DateRule {
  final _DateKind kind;

  /// Day for `Jn` (1-365) and `n` (0-365).
  final int day;

  /// Month (1-12), week (1-5, 5 = last) and weekday (0 = Sunday) for `Mm.w.d`.
  final int month;
  final int week;
  final int weekday;

  /// Local time of the transition in seconds (may be negative or exceed 24h).
  final int time;

  const _DateRule.julian(this.day, this.time)
    : kind = _DateKind.julian,
      month = 0,
      week = 0,
      weekday = 0;

  const _DateRule.zeroBased(this.day, this.time)
    : kind = _DateKind.zeroBased,
      month = 0,
      week = 0,
      weekday = 0;

  const _DateRule.monthWeekDay(this.month, this.week, this.weekday, this.time)
    : kind = _DateKind.monthWeekDay,
      day = 0;

  /// Local time of the transition in [year], in seconds since the epoch as if
  /// local time were UTC.
  int localSeconds(int year) {
    final int dayIndex; // days since 1970-01-01
    switch (kind) {
      case _DateKind.julian:
        // Jn: 1-365, February 29 is never counted.
        var d = day - 1;
        if (_isLeapYear(year) && day >= 60) d += 1;
        dayIndex = _daysFromCivil(year, 1, 1) + d;
        break;
      case _DateKind.zeroBased:
        // n: 0-365, February 29 is counted in leap years.
        dayIndex = _daysFromCivil(year, 1, 1) + day;
        break;
      case _DateKind.monthWeekDay:
        final first = _daysFromCivil(year, month, 1);
        // 1970-01-01 was a Thursday (4).
        final firstWeekday = (first + 4) % 7;
        var dayOfMonth = 1 + (weekday - firstWeekday + 7) % 7 + (week - 1) * 7;
        final monthLength = _daysInMonth(year, month);
        while (dayOfMonth > monthLength) {
          dayOfMonth -= 7;
        }
        dayIndex = first + dayOfMonth - 1;
        break;
    }
    return dayIndex * 86400 + time;
  }
}

enum _DateKind { julian, zeroBased, monthWeekDay }

/// A parsed POSIX TZ string.
class PosixTz {
  /// Standard time abbreviation, e.g. `EST` or `+03`.
  final String stdName;

  /// Standard time offset from UTC in seconds (east positive).
  final int stdOffset;

  /// Daylight saving time abbreviation, or null if there is no DST.
  final String? dstName;

  /// Daylight saving time offset from UTC in seconds (east positive).
  final int? dstOffset;

  final _DateRule? _start;
  final _DateRule? _end;

  PosixTz._(
    this.stdName,
    this.stdOffset,
    this.dstName,
    this.dstOffset,
    this._start,
    this._end,
  );

  /// Whether this TZ string describes recurring daylight saving time.
  bool get hasRule => dstName != null && _start != null && _end != null;

  /// Parses a POSIX TZ string. Returns null if it is empty or malformed.
  static PosixTz? tryParse(String tz) {
    if (tz.isEmpty) return null;
    try {
      return _Parser(tz).parse();
    } on FormatException {
      return null;
    }
  }

  /// Transitions for the years [fromYear] to [toYear] (inclusive), sorted by
  /// time. Years are proleptic Gregorian years of the local date.
  List<PosixTransition> transitions(int fromYear, int toYear) {
    final result = <PosixTransition>[];
    if (!hasRule) return result;
    for (var year = fromYear; year <= toYear; year++) {
      // The start time is given in standard local time, the end time in
      // daylight saving local time.
      result.add(
        PosixTransition(_start!.localSeconds(year) - stdOffset, isDst: true),
      );
      result.add(
        PosixTransition(_end!.localSeconds(year) - dstOffset!, isDst: false),
      );
    }
    result.sort((a, b) => a.at.compareTo(b.at));
    return result;
  }
}

class _Parser {
  final String s;
  int i = 0;

  _Parser(this.s);

  bool get _atEnd => i >= s.length;
  String get _c => s[i];

  PosixTz parse() {
    final stdName = _name();
    final stdOffset = -_hms(allowSign: true, maxHours: 24);
    String? dstName;
    int? dstOffset;
    _DateRule? start;
    _DateRule? end;
    if (!_atEnd && _c != ',') {
      dstName = _name();
      if (!_atEnd && _c != ',') {
        dstOffset = -_hms(allowSign: true, maxHours: 24);
      } else {
        dstOffset = stdOffset + 3600;
      }
      if (!_atEnd) {
        _expect(',');
        start = _dateRule();
        _expect(',');
        end = _dateRule();
      }
    }
    if (!_atEnd) throw FormatException('Trailing characters', s, i);
    return PosixTz._(stdName, stdOffset, dstName, dstOffset, start, end);
  }

  String _name() {
    if (_atEnd) throw FormatException('Missing name', s, i);
    if (_c == '<') {
      final close = s.indexOf('>', i);
      if (close < 0) throw FormatException('Unterminated <name>', s, i);
      final name = s.substring(i + 1, close);
      i = close + 1;
      if (name.isEmpty) throw FormatException('Empty name', s, i);
      return name;
    }
    final startIndex = i;
    while (!_atEnd && _isAlpha(_c)) {
      i++;
    }
    if (i - startIndex < 3) throw FormatException('Name too short', s, i);
    return s.substring(startIndex, i);
  }

  /// `[+-]hh[:mm[:ss]]` in seconds.
  int _hms({required bool allowSign, required int maxHours}) {
    var sign = 1;
    if (!_atEnd && (_c == '+' || _c == '-')) {
      if (!allowSign) throw FormatException('Unexpected sign', s, i);
      if (_c == '-') sign = -1;
      i++;
    }
    final hours = _int(maxHours);
    var minutes = 0;
    var seconds = 0;
    if (!_atEnd && _c == ':') {
      i++;
      minutes = _int(59);
      if (!_atEnd && _c == ':') {
        i++;
        seconds = _int(59);
      }
    }
    return sign * (hours * 3600 + minutes * 60 + seconds);
  }

  _DateRule _dateRule() {
    if (_atEnd) throw FormatException('Missing date rule', s, i);
    if (_c == 'J') {
      i++;
      final day = _int(365);
      if (day < 1) throw FormatException('Julian day out of range', s, i);
      return _DateRule.julian(day, _time());
    }
    if (_c == 'M') {
      i++;
      final month = _int(12);
      _expect('.');
      final week = _int(5);
      _expect('.');
      final weekday = _int(6);
      if (month < 1 || week < 1) {
        throw FormatException('Month/week out of range', s, i);
      }
      return _DateRule.monthWeekDay(month, week, weekday, _time());
    }
    return _DateRule.zeroBased(_int(365), _time());
  }

  /// Optional `/time`; default is 02:00:00. RFC 8536 allows -167..167 hours.
  int _time() {
    if (!_atEnd && _c == '/') {
      i++;
      return _hms(allowSign: true, maxHours: 167);
    }
    return 2 * 3600;
  }

  int _int(int max) {
    final startIndex = i;
    while (!_atEnd && _isDigit(_c)) {
      i++;
    }
    if (i == startIndex) throw FormatException('Expected number', s, i);
    final value = int.parse(s.substring(startIndex, i));
    if (value > max) throw FormatException('Number out of range', s, i);
    return value;
  }

  void _expect(String ch) {
    if (_atEnd || _c != ch) throw FormatException('Expected "$ch"', s, i);
    i++;
  }

  static bool _isAlpha(String c) {
    final u = c.codeUnitAt(0);
    return (u >= 0x41 && u <= 0x5a) || (u >= 0x61 && u <= 0x7a);
  }

  static bool _isDigit(String c) {
    final u = c.codeUnitAt(0);
    return u >= 0x30 && u <= 0x39;
  }
}

bool _isLeapYear(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;

int _daysInMonth(int y, int m) {
  const days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  return (m == 2 && _isLeapYear(y)) ? 29 : days[m - 1];
}

/// Days since 1970-01-01 for a proleptic Gregorian date (Howard Hinnant's
/// days_from_civil).
int _daysFromCivil(int y, int m, int d) {
  final yy = m <= 2 ? y - 1 : y;
  final era = (yy >= 0 ? yy : yy - 399) ~/ 400;
  final yoe = yy - era * 400;
  final mp = (m + 9) % 12;
  final doy = (153 * mp + 2) ~/ 5 + d - 1;
  final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy;
  return era * 146097 + doe - 719468;
}

/// Year (UTC) of an instant in seconds since the epoch.
int yearOfSeconds(int seconds) =>
    DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true).year;
