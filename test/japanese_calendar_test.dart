// test/japanese_calendar_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:worldtime/features/ephemeris/utils/japanese_calendar_utils.dart';

void main() {
  setUpAll(() {
    tz.initializeTimeZones();
  });

  group('JapaneseCalendarUtils 旧暦計算テスト', () {
    test('2026年1月27日は12月9日', () {
      final result = JapaneseCalendarUtils.calculateLunarDatePrecise(2026, 1, 27);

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
        if (line.trim().isEmpty) continue;
        final parts = line.split(',');
        if (parts.length < 5) continue;

        final dateParts = parts[0].split('-');
        if (dateParts.length < 3) continue;

        final year = int.tryParse(dateParts[0]);
        final month = int.tryParse(dateParts[1]);
        final day = int.tryParse(dateParts[2]);
        if (year == null || month == null || day == null) continue;

        // 2026年1月のみテスト
        if (year != 2026 || month != 1) continue;

        final expectedMonth = int.tryParse(parts[2]);
        final expectedDay = int.tryParse(parts[3]);
        if (expectedMonth == null || expectedDay == null) continue;
        final expectedRokuyo = parts[4].trim();

        final result = JapaneseCalendarUtils.calculateLunarDatePrecise(year, month, day);
        final rokuyo = JapaneseCalendarUtils.calculateRokuyo(year, month, day);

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
        if (line.trim().isEmpty) continue;
        final parts = line.split(',');
        if (parts.length < 5) continue;

        final dateParts = parts[0].split('-');
        if (dateParts.length < 3) continue;

        final year = int.tryParse(dateParts[0]);
        final month = int.tryParse(dateParts[1]);
        final day = int.tryParse(dateParts[2]);
        if (year == null || month == null || day == null) continue;

        // 2020-2030年の毎月1日と15日のみテスト（サンプリング）
        if (year < 2020 || year > 2030) continue;
        if (day != 1 && day != 15) continue;

        final expectedMonth = int.tryParse(parts[2]);
        final expectedDay = int.tryParse(parts[3]);
        if (expectedMonth == null || expectedDay == null) continue;

        final result = JapaneseCalendarUtils.calculateLunarDatePrecise(year, month, day);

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
      final rokuyo = JapaneseCalendarUtils.calculateRokuyo(2026, 1, 27);
      expect(rokuyo.name, '友引');
    });
  });
}
