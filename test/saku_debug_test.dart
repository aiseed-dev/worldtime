// test/saku_debug_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:worldtime/features/ephemeris/utils/lunar_calendar_utils.dart';

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  test('2020-01-01 付近の朔を計算', () {
    const tzOffsetDays = 9.0 / 24.0; // JST = UTC+9

    // 2020年1月1日から朔を探す
    final jd0 = dateToJD(2020, 1, 1, tzOffsetDays);
    final sakuJD = findSaku(jd0);

    // UTC での結果
    final (utcY, utcM, utcD, utcH, utcMin) = jdToDateTime(sakuJD);

    // JST での結果
    final jstJD = sakuJD + tzOffsetDays;
    final (jstY, jstM, jstD, jstH, jstMin) = jdToDateTime(jstJD);

    print('\n=== 2020-01-01 付近の朔 ===');
    print('入力日: 2020-01-01');
    print('朔のJD: $sakuJD');
    print('朔(UTC): $utcY/$utcM/$utcD $utcH:${utcMin.toString().padLeft(2, '0')}');
    print('朔(JST): $jstY/$jstM/$jstD $jstH:${jstMin.toString().padLeft(2, '0')}');

    // 2020年の朔をいくつか計算
    print('\n=== 2020年の朔一覧（JST） ===');
    var searchJD = dateToJD(2019, 12, 1, tzOffsetDays);
    for (var i = 0; i < 14; i++) {
      final saku = findSaku(searchJD);
      final jst = saku + tzOffsetDays;
      final (y, m, d, h, min) = jdToDateTime(jst);
      final dateStr = '$y/${m.toString().padLeft(2, '0')}/${d.toString().padLeft(2, '0')}';
      final timeStr = '${h.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}';
      print('朔 $i: $dateStr $timeStr (JD=$saku)');
      searchJD = saku + 30;
    }
  });
}
