//timezone_utils.dart
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';

/// 指定されたタイムゾーンの現在時刻を取得
tz.TZDateTime? getCurrentTimeInTimezone(String timezone) {
  try {
    final tzLocation = tz.getLocation(timezone);
    return tz.TZDateTime.now(tzLocation);
  } catch (e) {
    return null;
  }
}

/// 日付文字列を取得（例: 10月27日(月)）
String getDateString(DateTime dateTime) {
  return DateFormat('M月d日(E)', 'ja').format(dateTime);
}

/// タイムゾーン名称を取得
String? getTimezoneName(String timezone, int millisecondsSinceEpoch) {
  try {
    final tzLocation = tz.getLocation(timezone);
    return tzLocation
        .lookupTimeZone(millisecondsSinceEpoch)
        .timeZone
        .abbreviation;
  } catch (e) {
    return null;
  }
}

/// UTC時差文字列を取得（例: +9）
String getUtcOffsetString(String timezone, int millisecondsSinceEpoch) {
  try {
    final tzLocation = tz.getLocation(timezone);
    final offset = tzLocation
        .lookupTimeZone(millisecondsSinceEpoch)
        .timeZone
        .offset
        .inMilliseconds;
    return formatOffset(offset);
  } catch (e) {
    return 'Error';
  }
}

/// 音声読み上げ用UTC時差文字列を取得
/// 例: 「協定世界時より5時間遅れています」「協定世界時より9時間進んでいます」
String getUtcOffsetSpeechText(String timezone, int millisecondsSinceEpoch) {
  try {
    final tzLocation = tz.getLocation(timezone);
    final offset = tzLocation
        .lookupTimeZone(millisecondsSinceEpoch)
        .timeZone
        .offset
        .inMilliseconds;
    final totalMinutes = offset ~/ (1000 * 60);
    final hours = totalMinutes.abs() ~/ 60;
    final minutes = totalMinutes.abs() % 60;

    if (totalMinutes == 0) {
      return '協定世界時と同じ時刻です';
    }

    String timeDiff;
    if (hours > 0 && minutes > 0) {
      timeDiff = '$hours時間$minutes分';
    } else if (hours > 0) {
      timeDiff = '$hours時間';
    } else {
      timeDiff = '$minutes分';
    }

    if (totalMinutes > 0) {
      return '協定世界時より$timeDiff進んでいます';
    } else {
      return '協定世界時より$timeDiff遅れています';
    }
  } catch (e) {
    return '';
  }
}

String formatOffset(int offset) {
  if (offset == 0) {
    return '+00';
  }

  final sign = offset.isNegative ? '-' : '+';
  final absoluteOffset = offset.abs() ~/ (60 * 1000);
  final hours = absoluteOffset ~/ 60;
  final minutes = absoluteOffset % 60;

  return (minutes == 0)
      ? '$sign${hours.toString().padLeft(2, '0')}'
      : '$sign${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
}

String utcOffsetText(String abbr, int offset) {
  if (abbr.startsWith('+') || abbr.startsWith('-')) {
    return 'UTC$abbr';
  }
  return '$abbr UTC${formatOffset(offset)}';
}

bool hasTimeChange(String timezone) {
  try {
    final millisecondsSinceEpoch = DateTime.now().millisecondsSinceEpoch;
    final tzLocation = tz.getLocation(timezone);
    final tzInstant = tzLocation.lookupTimeZone(millisecondsSinceEpoch);
    return tzInstant.end < millisecondsSinceEpoch + 365 * 24 * 60 * 60 * 1000;
  } catch (e) {
    return false;
  }
}

/// タイムゾーン情報（UTCオフセット + DST情報）を取得
///
/// [millisecondsSinceEpoch] を省くと今の時点で調べる
TimezoneDisplayInfo getTimezoneDisplayInfo(
  String timezone, [
  int? millisecondsSinceEpoch,
]) {
  try {
    final at = millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch;
    final tzLocation = tz.getLocation(timezone);
    final tzInstant = tzLocation.lookupTimeZone(at);
    final timeZone = tzInstant.timeZone;
    final offset = timeZone.offset.inMilliseconds;
    final abbr = timeZone.abbreviation;
    final isDst = timeZone.isDst;
    final end = tzInstant.end;

    // DSTの有無を判定
    bool hasDst = false;
    if (isDst) {
      hasDst = true;
    } else {
      if (end < at + 365 * 24 * 60 * 60 * 1000) {
        final nextTzInstant = tzLocation.lookupTimeZone(end);
        hasDst = nextTzInstant.timeZone.isDst;
      }
    }

    return TimezoneDisplayInfo(
      utcOffsetText: utcOffsetText(abbr, offset),
      hasDst: hasDst,
      isDst: isDst,
    );
  } catch (e) {
    return TimezoneDisplayInfo(
      utcOffsetText: 'Error',
      hasDst: false,
      isDst: false,
    );
  }
}

String? getTimeDifferenceString(
  String timezoneName,
  String locationName,
  String? baseTimezoneName,
  String? baseLocationName,
  int millisecondsSinceEpoch,
) {
  if (baseTimezoneName == null || baseLocationName == null) {
    return null;
  }

  try {
    final tzLocation = tz.getLocation(timezoneName);
    final timeZone = tzLocation.lookupTimeZone(millisecondsSinceEpoch).timeZone;
    final tzBaseLocation = tz.getLocation(baseTimezoneName);
    final baseTimeZone = tzBaseLocation
        .lookupTimeZone(millisecondsSinceEpoch)
        .timeZone;

    final differ = (timeZone.offset - baseTimeZone.offset).inMilliseconds;
    final isAhead = differ > 0;
    final absDiffer = differ.abs();
    final diffHours = absDiffer ~/ (1000 * 3600);
    final diffMinutes = (absDiffer % (1000 * 3600)) ~/ (1000 * 60);

    if (differ == 0) {
      return null;
    }

    // 時間と分の表示を構築
    String timeDiff = '';
    if (diffHours > 0 && diffMinutes > 0) {
      timeDiff = '$diffHours時間$diffMinutes分';
    } else if (diffHours > 0) {
      timeDiff = '$diffHours時間';
    } else {
      timeDiff = '$diffMinutes分';
    }

    return '現在の$baseLocationNameと$locationNameとの時差は、$timeDiffです。'
        '$baseLocationNameの方が、$timeDiff${isAhead ? '遅れて' : '進んで'}います。';
  } catch (e) {
    return null; // またはエラーメッセージ
  }
}

/// タイムゾーン表示情報
/// 表示している時刻が、どの種類の時間か
enum ZoneTimeKind {
  /// 夏時間のない地域の標準時間
  standard,

  /// 夏時間
  daylight,

  /// 夏時間のある地域の、今は標準時間
  standardWithDaylight,
}

class TimezoneDisplayInfo {
  final String utcOffsetText;
  final bool hasDst;
  final bool isDst;

  TimezoneDisplayInfo({
    required this.utcOffsetText,
    required this.hasDst,
    required this.isDst,
  });

  ZoneTimeKind get kind => isDst
      ? ZoneTimeKind.daylight
      : hasDst
      ? ZoneTimeKind.standardWithDaylight
      : ZoneTimeKind.standard;
}

String formatOffsetJA(Duration offsetDifference) {
  // 差がゼロの場合は、何も表示しない
  if (offsetDifference.inMinutes == 0) {
    return '+0時間';
  }

  // 符号を決定（例: "+", "-")
  final sign = offsetDifference.isNegative ? '-' : '+';

  // Durationの絶対値を使って計算することで、符号の処理を簡単にする
  final absoluteDifference = offsetDifference.abs();

  // 時間を計算 (例: 90分 -> 1時間)
  final hours = absoluteDifference.inHours;

  // 分を計算 (例: 90分 -> 30分)
  // % 60 を使って、時間に含まれない残りの分だけを取り出す
  final minutes = absoluteDifference.inMinutes % 60;

  return (minutes == 0) ? '$sign$hours時間' : '$sign$hours時間$minutes分';
}

String getDayDiffText(int dayDiff) {
  if (dayDiff == 0) {
    return '今日';
  } else if (dayDiff == -1) {
    return '昨日';
  } else if (dayDiff == 1) {
    return '明日';
  } else {
    return '$dayDiff日差';
  }
}

/// タイムゾーンデータに遷移が入っている最終年。
/// scripts/update_tzdata.sh の EXPAND_UNTIL_YEAR と合わせる。
const int tzDataLastYear = 2100;

/// タイムゾーンの全遷移データをTSV形式で取得（[tzDataLastYear]年まで）
String getAllTimezoneTransitionsAsTsv(String timezone) {
  try {
    final location = tz.getLocation(timezone);
    final buffer = StringBuffer();

    // TSVヘッダー
    buffer.writeln('開始日時\t終了日時\t略称\tUTCオフセット\tサマータイム');

    // 最終年の12月31日 23:59:59 (UTC) のミリ秒
    final endOfLastYear = DateTime.utc(
      tzDataLastYear,
      12,
      31,
      23,
      59,
      59,
    ).millisecondsSinceEpoch;

    // 最初の遷移を取得
    var currentInstant = location.lookupTimeZone(
      tz.TZDateTime.minMillisecondsSinceEpoch + 24 * 3600 * 1000,
    );
    var processedStarts = <int>{};

    while (true) {
      final start = currentInstant.start;
      final end = currentInstant.end;

      // 無限ループ防止：同じstartを処理済みならbreak
      if (!processedStarts.add(start)) {
        break;
      }

      // 最終年を超えたら、そのデータは出力せずに終了
      if (start > endOfLastYear) {
        break;
      }

      // データを追加
      late String startStr;
      if (start == tz.TZDateTime.minMillisecondsSinceEpoch) {
        startStr = '';
      } else {
        final startTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
          location,
          start,
        );
        startStr = _formatDateTimeForTsv(startTime);
      }
      final endTime = end < endOfLastYear + 365 * 24 * 60 * 60 * 1000
          ? tz.TZDateTime.fromMillisecondsSinceEpoch(location, end - 1000)
          : null;

      final endStr = endTime != null ? _formatDateTimeForTsv(endTime) : '';

      final abbr = currentInstant.timeZone.abbreviation;
      final offset = formatOffset(
        currentInstant.timeZone.offset.inMilliseconds,
      );
      final isDst = currentInstant.timeZone.isDst ? 'true' : 'false';

      buffer.writeln('$startStr\t$endStr\t$abbr\tUTC$offset\t$isDst');

      // 次の遷移へ
      if (end > endOfLastYear) {
        break;
      }

      final nextInstant = location.lookupTimeZone(end);

      // 次の遷移が同じ場合は終了
      if (nextInstant.start == currentInstant.start) {
        break;
      }

      currentInstant = nextInstant;
    }

    return buffer.toString();
  } catch (e) {
    return 'エラー: タイムゾーンデータの取得に失敗しました\n$e';
  }
}

/// 日時をTSV用にフォーマット（ISO 8601形式: yyyy-MM-ddTHH:mm:ss）
String _formatDateTimeForTsv(tz.TZDateTime dateTime) {
  return DateFormat('yyyy-MM-ddTHH:mm:ss').format(dateTime);
}

/// タイムゾーンの遷移データを取得（1年前から3年後まで）
/// DstScheduleWidget用
List<Map<String, dynamic>> getTimezoneTransitions(String timezone) {
  try {
    final location = tz.getLocation(timezone);
    final now = DateTime.now().millisecondsSinceEpoch;
    final current = location.lookupTimeZone(now);

    final oneYearAgo = now - 365 * 24 * 60 * 60 * 1000;
    final threeYearsLater = now + 3 * 365 * 24 * 60 * 60 * 1000;

    final timezones = <Map<String, dynamic>>[];

    // 開始位置を決定
    var checkInstant = current;
    if (current.start > oneYearAgo) {
      // 1年以内にstartがあれば、前のタイムゾーンから開始
      if (current.start > 0) {
        checkInstant = location.lookupTimeZone(current.start - 1000);
      }
    }

    // 3年以内の開始のものを収集
    var tempInstant = checkInstant;
    while (tempInstant.start < threeYearsLater) {
      timezones.add({
        'instant': tempInstant,
        'start': tempInstant.start,
        'end': tempInstant.end,
      });

      final nextInstant = location.lookupTimeZone(tempInstant.end);
      if (nextInstant.start == tempInstant.start) break;

      tempInstant = nextInstant;
    }

    return timezones;
  } catch (e) {
    return [];
  }
}
