// 暦・天文計算の回帰テスト
//
// 修正したバグの再発防止:
// - 日干支の基準日誤り（1984-01-01は甲午であり甲子ではない）
// - 東経の地点で昼の長さが負になる（UTC分の折り返しバグ）
// - 春分越え判定の演算子優先順位バグ

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:worldtime/features/ephemeris/utils/ephemeris_utils.dart';
import 'package:worldtime/features/ephemeris/utils/japanese_calendar_utils.dart';

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  group('日干支（calculateEto）', () {
    // 検証: ユリウス通日による標準式 (JDN + 49) mod 60 = 干支番号（甲子=0）
    test('2024年1月1日は甲子', () {
      final eto = JapaneseCalendarUtils.calculateEto(2024, 1, 1);
      expect(eto.kanshi, '甲子');
    });

    test('2000年1月1日は戊午', () {
      final eto = JapaneseCalendarUtils.calculateEto(2000, 1, 1);
      expect(eto.kanshi, '戊午');
    });

    test('2000年1月7日は甲子', () {
      final eto = JapaneseCalendarUtils.calculateEto(2000, 1, 7);
      expect(eto.kanshi, '甲子');
    });

    test('2026年7月2日は丁丑', () {
      final eto = JapaneseCalendarUtils.calculateEto(2026, 7, 2);
      expect(eto.kanshi, '丁丑');
    });

    test('基準日より前の日付でも正しく計算できる', () {
      // 2023年12月31日は甲子の前日 = 癸亥
      final eto = JapaneseCalendarUtils.calculateEto(2023, 12, 31);
      expect(eto.kanshi, '癸亥');
    });
  });

  group('日の出・日の入り（calculateSunTimes）', () {
    test('東京の夏至前後: 昼の長さが正で14〜15時間', () {
      final sunTimes = EphemerisUtils.calculateSunTimes(
        date: DateTime.utc(2026, 7, 2),
        latitude: 35.68,
        longitude: 139.69,
      );

      expect(sunTimes.dayLength, isNotNull);
      expect(sunTimes.dayLength!.inMinutes, greaterThan(0));
      expect(sunTimes.dayLength!.inMinutes, inInclusiveRange(14 * 60, 15 * 60));

      // 日の出は日の入りより前
      expect(sunTimes.sunrise!.isBefore(sunTimes.sunset!), isTrue);
    });

    test('ロサンゼルス（西経）: 昼の長さが正', () {
      final sunTimes = EphemerisUtils.calculateSunTimes(
        date: DateTime.utc(2026, 7, 2),
        latitude: 34.05,
        longitude: -118.24,
      );

      expect(sunTimes.dayLength, isNotNull);
      expect(sunTimes.dayLength!.inMinutes, greaterThan(0));
      expect(sunTimes.sunrise!.isBefore(sunTimes.sunset!), isTrue);
    });

    test('東京の冬至前後: 昼の長さが9〜10時間', () {
      final sunTimes = EphemerisUtils.calculateSunTimes(
        date: DateTime.utc(2026, 12, 22),
        latitude: 35.68,
        longitude: 139.69,
      );

      expect(sunTimes.dayLength, isNotNull);
      expect(sunTimes.dayLength!.inMinutes, inInclusiveRange(9 * 60, 10 * 60));
    });
  });

  group('二十四節気（getNextSolarTerm）', () {
    test('3月10日からの次の節気は3月17日以降（春分を翌日と誤判定しない）', () {
      final (term, date) = JapaneseCalendarUtils.getNextSolarTerm(2026, 3, 10);
      expect(term.name, '春分');
      // 春分は3月20日前後（誤判定していた3月11日ではない）
      expect(date.isAfter(DateTime(2026, 3, 17)), isTrue,
          reason: '春分の判定が早すぎる: $date');
      expect(date.isBefore(DateTime(2026, 3, 24)), isTrue);
    });
  });
}
