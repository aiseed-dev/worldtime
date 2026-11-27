// 暦・天文計算の回帰テスト
//
// 修正したバグの再発防止:
// - 日干支の基準日誤り（1984-01-01は甲午であり甲子ではない）
// - 東経の地点で昼の長さが負になる（UTC分の折り返しバグ）
// - 春分越え判定の演算子優先順位バグ

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/features/ephemeris/utils/ephemeris_utils.dart';
import 'package:worldtime/features/ephemeris/utils/japanese_calendar_utils.dart';
import 'package:worldtime/features/ephemeris/utils/lunar_calendar_utils.dart'
    as lunar;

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

    test('標高が高いと日の出が早く、日の入りが遅くなる（俯角補正の符号）', () {
      // ラパス（標高約3,700m）: 俯角 ≈ 0.0353×√3767 ≈ 2.17°
      SunTimesData calc(double? elevation) => EphemerisUtils.calculateSunTimes(
        date: DateTime.utc(2026, 7, 2),
        latitude: -16.5,
        longitude: -68.15,
        elevation: elevation,
      );
      final sea = calc(null);
      final high = calc(3767);

      expect(high.sunrise!.isBefore(sea.sunrise!), isTrue);
      expect(high.sunset!.isAfter(sea.sunset!), isTrue);
      // 低緯度で俯角2°強 → 片側おおよそ8〜11分
      final diff = sea.sunrise!.difference(high.sunrise!).inMinutes;
      expect(diff, inInclusiveRange(8, 11));
    });
  });

  group('二十七宿（calculateNijushichiShuku）', () {
    // 宿曜経の規則: 旧暦の各月1日は決まった宿から始まり、1日に1宿進む
    // （正月=室, 2月=奎, ..., 8月=角, ..., 12月=虚）
    test('旧暦1月1日（旧正月）は室宿', () {
      // 2026年の旧正月は2月17日
      final shuku = JapaneseCalendarUtils.calculateNijushichiShuku(2026, 2, 17);
      expect(shuku.name, '室');
    });

    test('旧暦1月2日は壁宿（室の翌日）', () {
      final shuku = JapaneseCalendarUtils.calculateNijushichiShuku(2026, 2, 18);
      expect(shuku.name, '壁');
    });

    test('2025年の旧正月（1月29日）も室宿', () {
      final shuku = JapaneseCalendarUtils.calculateNijushichiShuku(2025, 1, 29);
      expect(shuku.name, '室');
    });

    test('2024年の旧正月（2月10日）も室宿', () {
      final shuku = JapaneseCalendarUtils.calculateNijushichiShuku(2024, 2, 10);
      expect(shuku.name, '室');
    });

    test('月ごとの開始宿の規則と一致する（1年分の自己整合性）', () {
      // 27宿の並び（角=0）に対する各月1日の開始宿index
      const monthStart = {
        1: 11, 2: 13, 3: 15, 4: 17, 5: 19, 6: 21,
        7: 24, 8: 0, 9: 2, 10: 4, 11: 7, 12: 9,
      };
      final tokyo = tz.getLocation('Asia/Tokyo');
      var date = DateTime.utc(2026, 1, 1);
      for (var i = 0; i < 365; i++) {
        final lunarDate = lunar.calculateLunarDatePrecise(
          tz.TZDateTime(tokyo, date.year, date.month, date.day, 12),
        );
        final expectedIndex =
            (monthStart[lunarDate.month]! + lunarDate.day - 1) % 27;
        final shuku = JapaneseCalendarUtils.calculateNijushichiShuku(
          date.year,
          date.month,
          date.day,
        );
        expect(shuku.index, expectedIndex,
            reason: '$date (旧暦${lunarDate.month}月${lunarDate.day}日)');
        date = date.add(const Duration(days: 1));
      }
    });
  });

  group('日家九星（calculateKyusei）', () {
    test('2026年1月1日は三碧木星（陽遁11日目）', () {
      // 2025年冬至(12/22)に最も近い甲子日 = 2025-12-21 が陽遁始め（一白）
      final kyusei = JapaneseCalendarUtils.calculateKyusei(2026, 1, 1);
      expect(kyusei.name, '三碧木星');
    });

    test('2025年12月21日は陽遁始めの一白水星', () {
      final kyusei = JapaneseCalendarUtils.calculateKyusei(2025, 12, 21);
      expect(kyusei.name, '一白水星');
    });

    test('2024年1月1日は陽遁始めの一白水星', () {
      // 2023年冬至(12/22)に最も近い甲子日 = 2024-01-01
      final kyusei = JapaneseCalendarUtils.calculateKyusei(2024, 1, 1);
      expect(kyusei.name, '一白水星');
    });

    test('2024年6月29日は陰遁始めの九紫火星', () {
      // 2024年夏至(6/21)に最も近い甲子日 = 2024-06-29
      final kyusei = JapaneseCalendarUtils.calculateKyusei(2024, 6, 29);
      expect(kyusei.name, '九紫火星');
    });

    test('陽遁は昇順に進む（一白→二黒）', () {
      final d1 = JapaneseCalendarUtils.calculateKyusei(2025, 12, 21);
      final d2 = JapaneseCalendarUtils.calculateKyusei(2025, 12, 22);
      expect(d1.name, '一白水星');
      expect(d2.name, '二黒土星');
    });

    test('陰遁は降順に進む（九紫→八白）', () {
      final d1 = JapaneseCalendarUtils.calculateKyusei(2024, 6, 29);
      final d2 = JapaneseCalendarUtils.calculateKyusei(2024, 6, 30);
      expect(d1.name, '九紫火星');
      expect(d2.name, '八白土星');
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
