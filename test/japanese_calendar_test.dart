// test/japanese_calendar_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:worldtime/features/ephemeris/utils/japanese_calendar_utils.dart';

void main() {
  setUpAll(() {
    tz.initializeTimeZones();
  });

  group('JapaneseCalendarUtils 旧暦計算テスト', () {
    test('2026年1月27日は12月9日', () {
      final date = DateTime.utc(2026, 1, 27, 3); // JST noon
      final result = JapaneseCalendarUtils.calculateLunarDatePrecise(date);

      expect(result.$1, 12, reason: '月が一致しない');
      expect(result.$2, 9, reason: '日が一致しない');
      expect(result.$3, false, reason: '閏月ではないはず');
    });

    test('ゴールデンデータとの比較（2026年1月）', () {
      final file = File('test/qreki_golden_2020_2100.csv');
      final lines = file.readAsLinesSync();

      var errorCount = 0;
      final errors = <String>[];

      for (final line in lines) {
        final parts = line.split(',');
        final dateParts = parts[0].split('-');
        final year = int.parse(dateParts[0]);
        final month = int.parse(dateParts[1]);
        final day = int.parse(dateParts[2]);

        // 2026年1月のみテスト
        if (year != 2026 || month != 1) continue;

        final expectedMonth = int.parse(parts[2]);
        final expectedDay = int.parse(parts[3]);
        final expectedRokuyo = parts[4];

        // JST noon としてテスト
        final date = DateTime.utc(year, month, day, 3);
        final result = JapaneseCalendarUtils.calculateLunarDatePrecise(date);
        final rokuyo = JapaneseCalendarUtils.calculateRokuyo(date);

        if (result.$1 != expectedMonth || result.$2 != expectedDay) {
          errorCount++;
          errors.add(
            '$year-$month-$day: 期待=${expectedMonth}月${expectedDay}日, '
            '結果=${result.$1}月${result.$2}日'
          );
        }

        if (rokuyo.name != expectedRokuyo) {
          errors.add(
            '$year-$month-$day: 六曜期待=$expectedRokuyo, 結果=${rokuyo.name}'
          );
        }
      }

      if (errors.isNotEmpty) {
        print('\n=== エラー一覧 ===');
        for (final error in errors) {
          print(error);
        }
      }

      expect(errorCount, 0, reason: '$errorCount 件の日付が不一致');
    });

    test('ゴールデンデータとの比較（2020-2030年サンプル）', () {
      final file = File('test/qreki_golden_2020_2100.csv');
      final lines = file.readAsLinesSync();

      var totalTests = 0;
      var errorCount = 0;
      final errors = <String>[];

      for (final line in lines) {
        final parts = line.split(',');
        final dateParts = parts[0].split('-');
        final year = int.parse(dateParts[0]);
        final month = int.parse(dateParts[1]);
        final day = int.parse(dateParts[2]);

        // 2020-2030年の毎月1日と15日のみテスト（サンプリング）
        if (year < 2020 || year > 2030) continue;
        if (day != 1 && day != 15) continue;

        final expectedMonth = int.parse(parts[2]);
        final expectedDay = int.parse(parts[3]);

        final date = DateTime.utc(year, month, day, 3);
        final result = JapaneseCalendarUtils.calculateLunarDatePrecise(date);

        totalTests++;

        if (result.$1 != expectedMonth || result.$2 != expectedDay) {
          errorCount++;
          errors.add(
            '$year-$month-$day: 期待=${expectedMonth}月${expectedDay}日, '
            '結果=${result.$1}月${result.$2}日 (閏=${result.$3})'
          );
        }
      }

      print('\n=== テスト結果 ===');
      print('総テスト数: $totalTests');
      print('エラー数: $errorCount');
      print('成功率: ${((totalTests - errorCount) / totalTests * 100).toStringAsFixed(1)}%');

      if (errors.isNotEmpty) {
        print('\n=== エラー一覧（最大20件） ===');
        for (final error in errors.take(20)) {
          print(error);
        }
      }

      // 90%以上の精度を期待
      expect(errorCount / totalTests, lessThan(0.1),
          reason: 'エラー率が10%を超えています');
    });

    test('六曜の計算検証', () {
      // 2026年1月27日は友引
      final date = DateTime.utc(2026, 1, 27, 3);
      final rokuyo = JapaneseCalendarUtils.calculateRokuyo(date);
      expect(rokuyo.name, '友引');
    });
  });
}
