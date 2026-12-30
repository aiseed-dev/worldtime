// 日の出・日の入り計算の回帰テスト
//
// 修正したバグの再発防止:
// - 東経の地点で昼の長さが負になる（UTC分の折り返しバグ）
// - 標高による俯角補正の符号誤り

import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/features/ephemeris/utils/ephemeris_utils.dart';

void main() {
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
}
