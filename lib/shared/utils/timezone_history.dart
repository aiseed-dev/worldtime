import 'package:timezone/timezone.dart' as tz;

/// 同じ時間帯が続いた期間
class TimezonePeriod {
  /// 始まり（UTC のミリ秒）。記録の最初の期間では null
  final int? start;

  /// 終わり（UTC のミリ秒）。まだ終わりが決まっていないときは null
  final int? end;
  final tz.TimeZone zone;

  const TimezonePeriod(this.start, this.end, this.zone);
}

/// 変更の歴史の 1 項目
sealed class TimezoneHistoryItem {
  const TimezoneHistoryItem();

  /// 並べ替えに使う、始まりの時刻（UTC のミリ秒）
  int get at;
}

/// 標準時（または略称）の変更
class StandardTimeChange extends TimezoneHistoryItem {
  @override
  final int at;
  final tz.TimeZone before;
  final tz.TimeZone after;

  /// 変更の瞬間に、時計が指していた時刻のずれ（夏時間の間の変更では標準時と違う）
  final Duration clockBefore;
  final Duration clockAfter;

  const StandardTimeChange({
    required this.at,
    required this.before,
    required this.after,
    required this.clockBefore,
    required this.clockAfter,
  });

  /// 地方平均時から、初めて標準時になった
  bool get isFirstStandardTime =>
      before.abbreviation == 'LMT' && after.abbreviation != 'LMT';

  bool get isNameOnly => before.offset == after.offset;
}

/// 同じ決まりで続いた夏時間（年ごとの期間をまとめたもの）
class DaylightTimeSeries extends TimezoneHistoryItem {
  final List<TimezonePeriod> periods;

  /// 夏時間の前の標準時
  final tz.TimeZone standard;

  /// [getTimezoneHistory] が調べた範囲より後も、同じ決まりで続く
  final bool continues;

  const DaylightTimeSeries(this.periods, this.standard, this.continues);

  @override
  int get at => periods.first.start!;

  tz.TimeZone get zone => periods.first.zone;
  Duration get saving => zone.offset - standard.offset;
}

/// その時間帯の時計が指す日時（UTC の DateTime に入れて返す）
DateTime wallClock(int ms, Duration offset) =>
    DateTime.fromMillisecondsSinceEpoch(
      ms + offset.inMilliseconds,
      isUtc: true,
    );

/// tzdata にある期間を、古い順にすべて返す
List<TimezonePeriod> getTimezonePeriods(String timezone) {
  final location = tz.getLocation(timezone);
  final result = <TimezonePeriod>[];
  var instant = location.lookupTimeZone(
    tz.TZDateTime.minMillisecondsSinceEpoch,
  );

  while (true) {
    final isFirst = instant.start <= tz.TZDateTime.minMillisecondsSinceEpoch;
    final isLast = instant.end >= tz.TZDateTime.maxMillisecondsSinceEpoch;
    final last = result.lastOrNull;
    if (last != null && _sameZone(last.zone, instant.timeZone)) {
      // 時計も略称も変わらない切り替えは、1 つの期間にまとめる
      result.last = TimezonePeriod(
        last.start,
        isLast ? null : instant.end,
        last.zone,
      );
    } else {
      result.add(
        TimezonePeriod(
          isFirst ? null : instant.start,
          isLast ? null : instant.end,
          instant.timeZone,
        ),
      );
    }
    if (isLast) return result;
    instant = location.lookupTimeZone(instant.end);
  }
}

/// 今から 1 年の間に使う、UTC との差（小さい順）。夏時間のある地点では 2 つになる
List<Duration> getUpcomingOffsets(String timezone, {DateTime? now}) {
  final from = (now ?? DateTime.now()).millisecondsSinceEpoch;
  final until = from + const Duration(days: 365).inMilliseconds;
  return {
    for (final p in getTimezonePeriods(timezone))
      if ((p.end == null || p.end! > from) &&
          (p.start == null || p.start! < until))
        p.zone.offset,
  }.toList()..sort();
}

bool _sameZone(tz.TimeZone a, tz.TimeZone b) =>
    a.offset == b.offset &&
    a.abbreviation == b.abbreviation &&
    a.isDst == b.isDst;

/// 変更の歴史を、古い順に返す
///
/// 夏時間は、毎年続いていて、始まりと終わりの月が同じものを 1 つにまとめる。
/// 先の予定は [now] の 3 年後に始まるものまで（都市の詳細の一覧と同じ）。
List<TimezoneHistoryItem> getTimezoneHistory(String timezone, {DateTime? now}) {
  final base = now ?? DateTime.now();
  final until = base.add(const Duration(days: 3 * 365)).millisecondsSinceEpoch;
  final periods = getTimezonePeriods(timezone);
  final items = <TimezoneHistoryItem>[];

  // 最初の標準時。夏時間から始まる記録はないが、あっても止まらないようにする
  var standard = periods
      .firstWhere((p) => !p.zone.isDst, orElse: () => periods.first)
      .zone;
  final series = <TimezonePeriod>[];
  tz.TimeZone? seriesStandard;

  void closeSeries({bool continues = false}) {
    if (series.isEmpty) return;
    items.add(DaylightTimeSeries(List.of(series), seriesStandard!, continues));
    series.clear();
  }

  for (var i = 1; i < periods.length; i++) {
    final previous = periods[i - 1];
    final period = periods[i];
    final start = period.start!;

    if (start > until) {
      closeSeries(
        continues: periods
            .skip(i)
            .any((p) => series.isNotEmpty && _continuesSeries(series.last, p)),
      );
      return items;
    }

    StandardTimeChange change(tz.TimeZone after) => StandardTimeChange(
      at: start,
      before: standard,
      after: after,
      clockBefore: previous.zone.offset,
      clockAfter: period.zone.offset,
    );

    if (!period.zone.isDst) {
      if (!_sameZone(period.zone, standard)) {
        closeSeries();
        items.add(change(period.zone));
        standard = period.zone;
      }
      continue;
    }

    // 夏時間の間に標準時が変わった（サモアの日付変更線の移動など）。
    // 夏時間と次の標準時が同じだけ動いていれば、ここで変わったとみなす
    if (previous.zone.isDst) {
      final next = periods.skip(i).where((p) => !p.zone.isDst).firstOrNull;
      final moved = period.zone.offset - previous.zone.offset;
      if (next != null &&
          moved != Duration.zero &&
          next.zone.offset - standard.offset == moved) {
        closeSeries();
        items.add(change(next.zone));
        standard = next.zone;
      }
    }

    if (series.isNotEmpty && !_continuesSeries(series.last, period)) {
      closeSeries();
    }
    if (series.isEmpty) seriesStandard = standard;
    series.add(period);
  }
  closeSeries();
  return items;
}

/// [next] が、[last] と同じ決まりの次の年の夏時間か
bool _continuesSeries(TimezonePeriod last, TimezonePeriod next) {
  if (!_sameZone(last.zone, next.zone)) return false;
  final a = wallClock(last.start!, last.zone.offset);
  final b = wallClock(next.start!, next.zone.offset);
  if (b.year - a.year != 1 || a.month != b.month) return false;
  if (last.end == null || next.end == null) return last.end == next.end;
  return wallClock(last.end! - 1000, last.zone.offset).month ==
      wallClock(next.end! - 1000, next.zone.offset).month;
}

/// UTC との差（UTC+09、UTC+05:30、UTC+09:18:59）
String formatUtcOffset(Duration offset) {
  final seconds = offset.inSeconds.abs();
  String two(int n) => n.toString().padLeft(2, '0');
  final h = two(seconds ~/ 3600);
  final m = two(seconds ~/ 60 % 60);
  final s = two(seconds % 60);
  final sign = offset.isNegative ? '-' : '+';
  if (s != '00') return 'UTC$sign$h:$m:$s';
  return m == '00' ? 'UTC$sign$h' : 'UTC$sign$h:$m';
}
