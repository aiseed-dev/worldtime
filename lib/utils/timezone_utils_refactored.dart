// timezone_utils_refactored.dart
// リファクタリング版 - Temporal API互換を意識した設計
// オリジナル: timezone_utils.dart

import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';

/// タイムゾーン情報を保持するクラス
class TimezoneInfo {
  final int offsetMs; // UTCオフセット（ミリ秒）
  final String abbreviation; // 略称（JST, EST等）
  final bool isDst; // サマータイム中か
  final int? nextTransitionMs; // 次の遷移時刻（ミリ秒）

  const TimezoneInfo({
    required this.offsetMs,
    required this.abbreviation,
    required this.isDst,
    this.nextTransitionMs,
  });

  /// オフセットを時間で取得
  double get offsetHours => offsetMs / (1000 * 60 * 60);

  /// オフセットを分で取得
  int get offsetMinutes => offsetMs ~/ (1000 * 60);

  /// UTC+9:00 形式のオフセット文字列
  String get offsetString {
    if (offsetMs == 0) return 'UTC±0';

    final sign = offsetMs > 0 ? '+' : '-';
    final absMinutes = offsetMs.abs() ~/ (1000 * 60);
    final hours = absMinutes ~/ 60;
    final minutes = absMinutes % 60;

    return minutes == 0
        ? 'UTC$sign$hours'
        : 'UTC$sign$hours:${minutes.toString().padLeft(2, '0')}';
  }

  /// 表示用テキスト（例: "JST UTC+9"）
  String get displayText {
    if (abbreviation.startsWith('+') || abbreviation.startsWith('-')) {
      return 'UTC$abbreviation';
    }
    return '$abbreviation ${offsetString.replaceFirst('UTC', '')}';
  }
}

/// タイムゾーンユーティリティクラス
class TimezoneUtils {
  /// 指定タイムゾーンの現在の情報を取得
  static TimezoneInfo? getInfo(String timezone, {DateTime? at}) {
    try {
      final location = tz.getLocation(timezone);
      final ms = (at ?? DateTime.now()).millisecondsSinceEpoch;
      final instant = location.lookupTimeZone(ms);
      final timeZone = instant.timeZone;

      return TimezoneInfo(
        offsetMs: timeZone.offset,
        abbreviation: timeZone.abbreviation,
        isDst: timeZone.isDst,
        nextTransitionMs: instant.end < _maxFutureMs ? instant.end : null,
      );
    } catch (e) {
      return null;
    }
  }

  /// 指定タイムゾーンの現在時刻を取得
  static DateTime? getCurrentTime(String timezone) {
    try {
      final location = tz.getLocation(timezone);
      return tz.TZDateTime.now(location);
    } catch (e) {
      return null;
    }
  }

  /// DST（サマータイム）が適用されるタイムゾーンか
  static bool hasDst(String timezone) {
    try {
      final location = tz.getLocation(timezone);
      final now = DateTime.now().millisecondsSinceEpoch;
      final current = location.lookupTimeZone(now);

      if (current.timeZone.isDst) return true;

      // 1年以内に遷移があるかチェック
      if (current.end < now + _oneYearMs) {
        final next = location.lookupTimeZone(current.end);
        return next.timeZone.isDst;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// 2つのタイムゾーン間の時差を取得（ミリ秒）
  static int? getTimeDifferenceMs(
    String timezone1,
    String timezone2, {
    DateTime? at,
  }) {
    final info1 = getInfo(timezone1, at: at);
    final info2 = getInfo(timezone2, at: at);
    if (info1 == null || info2 == null) return null;
    return info1.offsetMs - info2.offsetMs;
  }

  /// 時差の表示文字列を取得
  static String? getTimeDifferenceText(
    String timezone1,
    String location1Name,
    String timezone2,
    String location2Name,
  ) {
    final diffMs = getTimeDifferenceMs(timezone1, timezone2);
    if (diffMs == null || diffMs == 0) return null;

    final isAhead = diffMs > 0;
    final absMs = diffMs.abs();
    final hours = absMs ~/ (1000 * 60 * 60);
    final minutes = (absMs % (1000 * 60 * 60)) ~/ (1000 * 60);

    String timeDiff;
    if (hours > 0 && minutes > 0) {
      timeDiff = '$hours時間$minutes分';
    } else if (hours > 0) {
      timeDiff = '$hours時間';
    } else {
      timeDiff = '$minutes分';
    }

    return '$location2Nameの方が$location1Nameより$timeDiff${isAhead ? '進んで' : '遅れて'}います';
  }

  // 定数
  static const _oneYearMs = 365 * 24 * 60 * 60 * 1000;
  static const _maxFutureMs = 2147483647000; // 2038年頃
}

/// 日付フォーマット関数
String formatDateJa(DateTime dateTime) {
  return DateFormat('M月d日(E)', 'ja').format(dateTime);
}

/// 日差テキスト
String getDayDiffText(int dayDiff) {
  switch (dayDiff) {
    case 0:
      return '今日';
    case -1:
      return '昨日';
    case 1:
      return '明日';
    default:
      return '$dayDiff日差';
  }
}
