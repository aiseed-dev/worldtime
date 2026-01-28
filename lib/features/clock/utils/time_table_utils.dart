import 'package:timezone/timezone.dart' as tz;

typedef TableItem = List<int>;
typedef Transition = ({int start, int end, TableItem tableItem});
typedef Transitions = List<Transition>;
typedef Cell = ({String text, bool isTransition, bool isDaytime, bool isNighttime});

Transition transition(int start, int end, n){
  final tableItem = List<int>.filled(n, 0);
  return (start: start, end: end, tableItem: tableItem);
}

void addTransition(Transitions transitions, tz.Location baseLoc, int len, int row, int trans, [int start = 0, int end = 0]){
  for (int i = 0; i < transitions.length; i++){
    if (transitions[i].start <= trans && trans < transitions[i].end){
      transitions[i].tableItem[row] = trans;
      return;
    }
  }
  if (start == 0) {
    final dt = tz.TZDateTime.fromMillisecondsSinceEpoch(baseLoc, trans);
    start = tz.TZDateTime(
        baseLoc,
        dt.year,
        dt.month,
        dt.day,
        0,
        0,
        0)
        .millisecondsSinceEpoch;
    end = start + 24 * 60 * 60 * 1000;
  }
  final t = transition(start, end, len);
  t.tableItem[row] = trans;
  transitions.add(t);
}

// タイムゾーンの変更日を計算する
Map<String, dynamic> caliculateTransitions(List<tz.Location> locs) {
  int tableLen = locs.length;
  int tableStart = 0;
  int tableEnd = 0;
  Transitions transitions = [];

  final baseLoc = locs[0];
  final tzNow = tz.TZDateTime.now(baseLoc);
  final msNow = tzNow.millisecondsSinceEpoch;
  tz.TzInstant baseInstant = baseLoc.lookupTimeZone(msNow);

  // 基準地点の当日にタイムゾーンの変更があるかどうかを計算して、当日のスタート時間を計算
  if ((msNow - baseInstant.start <= 24 * 60 * 60 * 1000) &&
      (tz.TZDateTime.fromMillisecondsSinceEpoch(
        baseLoc,
        baseInstant.start,
      ).day ==
          tzNow.day)) {
    if (tz.TZDateTime.fromMillisecondsSinceEpoch(
      baseLoc,
      baseInstant.start - 1,
    ).day ==
        tzNow.day) {
      tableStart = tz.TZDateTime(
        baseLoc,
        tzNow.year,
        tzNow.month,
        tzNow.day,
        0,
        0,
        0,
      ).millisecondsSinceEpoch;
    } else {
      tableStart = baseInstant.start;
    }
    final end =
        tz.TZDateTime(
          baseLoc,
          tzNow.year,
          tzNow.month,
          tzNow.day,
          23,
          59,
          59,
        ).millisecondsSinceEpoch +
            1000;
    addTransition(
      transitions,
      baseLoc,
      tableLen,
      0,
      baseInstant.start,
      tableStart,
      end,
    );
  } else {
    tableStart = tz.TZDateTime(
      baseLoc,
      tzNow.year,
      tzNow.month,
      tzNow.day,
      0,
      0,
      0,
    ).millisecondsSinceEpoch;
  }
  // 基準地点の当日以降のタイムゾーンの変更日を計算
  tableEnd = tableStart + 366 * 24 * 60 * 60 * 1000;
  while (baseInstant.end < tableEnd) {
    final dt = tz.TZDateTime.fromMillisecondsSinceEpoch(
      baseLoc,
      baseInstant.end - 1,
    );
    final dtNext = tz.TZDateTime.fromMillisecondsSinceEpoch(
      baseLoc,
      baseInstant.end,
    );
    if (dt.day == dtNext.day) {
      final start = tz.TZDateTime(
        baseLoc,
        dt.year,
        dt.month,
        dt.day,
        0,
        0,
        0,
      ).millisecondsSinceEpoch;
      final end =
          tz.TZDateTime(
            baseLoc,
            dt.year,
            dt.month,
            dt.day,
            23,
            59,
            59,
          ).millisecondsSinceEpoch +
              1000;
      addTransition(
        transitions,
        baseLoc,
        tableLen,
        0,
        baseInstant.end,
        start,
        end,
      );
    } else {
      final start = tz.TZDateTime(
        baseLoc,
        dt.year,
        dt.month,
        dt.day,
        0,
        0,
        0,
      ).millisecondsSinceEpoch;
      final end = baseInstant.end;
      addTransition(
        transitions,
        baseLoc,
        tableLen,
        0,
        baseInstant.end,
        start,
        end,
      );
      final start2 = baseInstant.end;
      final end2 =
          tz.TZDateTime(
            baseLoc,
            dtNext.year,
            dtNext.month,
            dtNext.day,
            23,
            59,
            59,
          ).millisecondsSinceEpoch +
              1000;
      addTransition(
        transitions,
        baseLoc,
        tableLen,
        0,
        baseInstant.end,
        start2,
        end2,
      );
    }
    baseInstant = baseLoc.lookupTimeZone(baseInstant.end);
  }
  // 基準地点以外のタイムゾーンの変更日を計算
  for (int i = 1; i < tableLen; i++) {
    final loc = locs[i];
    tz.TzInstant instant = loc.lookupTimeZone(tableStart);
    while (instant.end < tableEnd) {
      addTransition(transitions, baseLoc, tableLen, i, instant.end);
      instant = loc.lookupTimeZone(instant.end);
    }
  }
  transitions.sort((a, b) => a.start.compareTo(b.start));
  return {
    'transitions': transitions,
    'tableStart': tableStart,
  };
}

List<List<Cell>> caliculateCell(Transition transition, List<tz.Location> locs){
  final List<int> h = [];
  final List<int> m = [];
  final List<int> t = [];
  final List<int> nextH = [];
  final List<int> nextM = [];
  final start = transition.start;
  final end = transition.end;
  final tableItem = transition.tableItem;
  bool hasMinuteOffset = false;
  final List<List<Cell>> cell = []; //計算結果を格納するリスト

  for (int i = 0; i < locs.length; i++){
    final dt = tz.TZDateTime.fromMillisecondsSinceEpoch(locs[i], start);
    h.add(dt.hour);
    m.add(dt.minute);
    if (dt.minute > 0) {
      hasMinuteOffset = true;
    }
    if (tableItem[i] > 0) {
      final dm = (tableItem[i] - start) ~/ (60 * 1000);
      final dtt = start + ((dm + 59) ~/ 60) * 60 * 60 * 1000;
      t.add(dtt);
      final nextDt = tz.TZDateTime.fromMillisecondsSinceEpoch(locs[i], dtt);
      nextH.add(nextDt.hour);
      nextM.add(nextDt.minute);
      if (nextDt.minute > 0) {
        hasMinuteOffset = true;
      }
    } else {
      t.add(0);
      nextH.add(0);
      nextM.add(0);
    }
  }
  for (int i = 0; i < locs.length; i++){
    final List<Cell> row = [];
      var hour = h[i];
      var minute = hasMinuteOffset ? ':${m[i].toString().padLeft(2, '0')}' : '';
    for (int j = start; j < end; j += 60 * 60 * 1000){
      bool isTransition = false;
      if (j == t[i]) {
        hour = nextH[i];
        minute = hasMinuteOffset ? ':${nextM[i].toString().padLeft(2, '0')}' : '';
        isTransition = true;
      }
      final isDaytime = 8 <= hour && hour < 18;
      final isNighttime = hour >= 23  || hour < 6;
      row.add((text: '$hour$minute', isTransition: isTransition, isDaytime: isDaytime, isNighttime: isNighttime));
      hour += 1;
      hour %= 24;
    }
    cell.add(row);
  }
  return cell;
}

Map<String, dynamic> prepareTableData(timezones) {
  final List<tz.Location> locs = [];
  for (final timezone in timezones) {
    locs.add(tz.getLocation(timezone));
  }
  final result = caliculateTransitions(locs);
  final transitions = result['transitions'] as Transitions;
  final tableStart = result['tableStart'] as int;

  List<List<List<Cell>>> cells = [];
  List<String> titles = [];

  if (transitions.isEmpty) {
    final transEmpty = transition(
        tableStart, tableStart + 366 * 24 * 60 * 60 * 1000, locs.length);
    cells.add(caliculateCell(transEmpty, locs));
    titles.add('');
    return {
      'cells': cells,
      'titles': titles,
    };
  }
  var startMs = tableStart;
  for (int i = 0; i < transitions.length; i++) {
    final trans = transitions[i];
    if (startMs < trans.start) {
      final noTrans = transition(
          startMs, startMs + 24 * 60 * 60 * 1000, locs.length);
      cells.add(caliculateCell(noTrans, locs));
      final startDate = tz.TZDateTime.fromMillisecondsSinceEpoch(
          locs[0], startMs);
      var title = '${startDate.year}年${startDate.month}月${startDate.day}日';
      if (startMs < trans.start - 24 * 60 * 60 * 1000) {
        final endDate = tz.TZDateTime.fromMillisecondsSinceEpoch(
            locs[0], trans.start - 24 * 60 * 60 * 1000);
        title += '〜${endDate.year}年${endDate.month}月${endDate.day}日';
      }
      titles.add(title);
    }
    final transDate = tz.TZDateTime.fromMillisecondsSinceEpoch(
        locs[0], trans.start);
    titles.add('${transDate.year}年${transDate.month}月${transDate.day}日');
    cells.add(caliculateCell(trans, locs));
    startMs = trans.end;
  }
  // サマータイムがない地点で将来タイムゾーンの変更がある場合に、
  // 変更日の翌日以降の期間を表示する
  var flag = true;
  for (final loc in locs) {
    final tzInstant = loc.lookupTimeZone(startMs);
    if (tzInstant.end < startMs + 366 * 24 * 60 * 60 * 1000) {
      flag = false;
      break;
    }
  }
  if (flag) {
    final transDate = tz.TZDateTime.fromMillisecondsSinceEpoch(
        locs[0], startMs);
    titles.add('${transDate.year}年${transDate.month}月${transDate.day}日〜');
    final trans = transition(startMs, startMs + 24 * 60 * 60 * 1000, locs.length);
    cells.add(caliculateCell(trans, locs));
  }
  return {
    'cells': cells,
    'titles': titles,
  };
}