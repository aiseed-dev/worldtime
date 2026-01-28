// test/lunar_saku_boundary_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:worldtime/features/ephemeris/utils/lunar_calendar_utils.dart';

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  test('朔の時刻計算', () {
    const tzOffsetDays = 9.0 / 24.0; // JST = UTC+9

    // テストケース: (西暦年, 月, 日)
    // 記事より: 朔の時刻が23:55～00:05の「要注意の日」
    final testCases = [
      (1908, 9, 25),  // 九月朔 23:59
      (1913, 12, 27), // 十二月朔 23:59
      (1932, 10, 29), // 十月朔 23:56
      (1934, 10, 9),  // 九月朔 00:05
      (1967, 5, 9),   // 四月朔 23:55
      (2005, 12, 2),  // 十一月朔 00:01
      (2012, 6, 20),  // 五月朔 00:02
      (2017, 2, 26),  // 二月朔 23:58
    ];

    print('\n入力日付        計算結果(JST)');
    print('─' * 40);

    for (final (year, month, day) in testCases) {
      final jd0 = dateToJD(year, month, day, tzOffsetDays);
      final sakuJD = findSaku(jd0);

      final jstJD = sakuJD + tzOffsetDays;
      final (y, m, d, h, min) = jdToDateTime(jstJD);

      final inputStr = '$year/${month.toString().padLeft(2, '0')}/${day.toString().padLeft(2, '0')}';
      final resultStr = '$y/${m.toString().padLeft(2, '0')}/${d.toString().padLeft(2, '0')} ${h.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}';

      print('$inputStr   $resultStr');
    }

    print('─' * 40);
  });
}
