// test/japanese_calendar_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:qreki_dart/qreki_dart.dart';
import 'package:worldtime/features/ephemeris/utils/japanese_calendar_utils.dart';

void main() {
  group('JapaneseCalendarUtils vs qreki_dart comparison', () {
    // 2026年1月のテスト（koyomi8.comデータ）
    test('2026年1月1日', () {
      final date = DateTime(2026, 1, 1);

      // qreki_dart の結果
      final qreki = Kyureki.fromDate(date);
      print('qreki_dart: ${qreki.year}年${qreki.month}月${qreki.day}日 (閏月=${qreki.uruu})');
      print('六曜: ${qreki.rokuyouValue}');

      // 我々の実装の結果
      final our = JapaneseCalendarUtils.calculateLunarDatePrecise(date);
      print('Our impl: ${date.year}年${our.$1}月${our.$2}日 (閏月=${our.$3})');

      final ourRokuyo = JapaneseCalendarUtils.calculateRokuyo(date);
      print('六曜: ${ourRokuyo.name}');

      // koyomi8.com によると 2026/1/1 は 旧暦11月12日 先勝
      print('Expected (koyomi8.com): 11月12日 先勝');

      expect(our.$1, qreki.month, reason: '月が一致しない');
      expect(our.$2, qreki.day, reason: '日が一致しない');
    });

    test('2026年1月の各日を比較', () {
      print('\n=== 2026年1月の旧暦比較 ===');
      print('日付\t\tqreki_dart\t\t我々の実装\t\t一致');

      for (var day = 1; day <= 31; day++) {
        final date = DateTime(2026, 1, day);

        final qreki = Kyureki.fromDate(date);
        final our = JapaneseCalendarUtils.calculateLunarDatePrecise(date);

        final qrekiStr = '${qreki.month}月${qreki.day}日';
        final ourStr = '${our.$1}月${our.$2}日';
        final match = qreki.month == our.$1 && qreki.day == our.$2;

        print('1/${day.toString().padLeft(2)}\t\t$qrekiStr\t\t$ourStr\t\t${match ? "○" : "×"}');
      }
    });

    test('2026年1月の六曜比較', () {
      print('\n=== 2026年1月の六曜比較 ===');
      print('日付\t\tqreki_dart\t我々の実装\t一致');

      for (var day = 1; day <= 31; day++) {
        final date = DateTime(2026, 1, day);

        final qreki = Kyureki.fromDate(date);
        final ourRokuyo = JapaneseCalendarUtils.calculateRokuyo(date);

        final match = qreki.rokuyouValue == ourRokuyo.name;

        print('1/${day.toString().padLeft(2)}\t\t${qreki.rokuyouValue}\t\t${ourRokuyo.name}\t\t${match ? "○" : "×"}');
      }
    });

    test('朔日の計算', () {
      print('\n=== 朔日の計算テスト ===');

      // 2026年1月の朔日を計算
      final testDate = DateTime(2026, 1, 15);
      final prevNewMoon = JapaneseCalendarUtils.findPreviousNewMoon(testDate);
      final nextNewMoon = JapaneseCalendarUtils.findNextNewMoon(testDate);

      print('基準日: $testDate');
      print('直前の朔: $prevNewMoon');
      print('直後の朔: $nextNewMoon');

      // 太陽黄経
      final sunLong = JapaneseCalendarUtils.calculateSolarLongitudeHighPrecision(testDate);
      print('太陽黄経: $sunLong°');

      // 月黄経
      final moonLong = JapaneseCalendarUtils.calculateLunarLongitude(testDate);
      print('月黄経: $moonLong°');

      // 月齢（位相角）
      final phaseAngle = JapaneseCalendarUtils.calculateLunarPhaseAngle(testDate);
      print('位相角: $phaseAngle°');
    });

    test('太陽黄経の検証', () {
      print('\n=== 太陽黄経の検証 ===');

      // 2026年の春分（3月20日頃、太陽黄経0°）
      final springEquinox = DateTime(2026, 3, 20, 12);
      final sunLongSpring = JapaneseCalendarUtils.calculateSolarLongitudeHighPrecision(springEquinox);
      print('2026/3/20 12:00 太陽黄経: $sunLongSpring° (期待値: 0°付近)');

      // 2026年の夏至（6月21日頃、太陽黄経90°）
      final summerSolstice = DateTime(2026, 6, 21, 12);
      final sunLongSummer = JapaneseCalendarUtils.calculateSolarLongitudeHighPrecision(summerSolstice);
      print('2026/6/21 12:00 太陽黄経: $sunLongSummer° (期待値: 90°付近)');

      // 2026年の冬至（12月22日頃、太陽黄経270°）
      final winterSolstice = DateTime(2026, 12, 22, 12);
      final sunLongWinter = JapaneseCalendarUtils.calculateSolarLongitudeHighPrecision(winterSolstice);
      print('2026/12/22 12:00 太陽黄経: $sunLongWinter° (期待値: 270°付近)');
    });
  });
}
