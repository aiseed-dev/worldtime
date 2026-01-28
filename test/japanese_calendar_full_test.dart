// test/japanese_calendar_full_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:worldtime/features/ephemeris/utils/japanese_calendar_utils.dart';

void main() {
  setUpAll(() {
    tz.initializeTimeZones();
  });

  test('ゴールデンデータ全件チェック（2020-2100年）', () {
    final file = File('test/qreki_golden_2020_2100.csv');
    final lines = file.readAsLinesSync();

    var totalTests = 0;
    var errorCount = 0;
    final errors = <String>[];

    // 閏月の整合性チェック用
    int? prevMonth;
    bool? prevIsLeap;
    int? prevDay;
    String? prevDate;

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

      final expectedMonth = int.tryParse(parts[2]);
      final expectedDay = int.tryParse(parts[3]);
      if (expectedMonth == null || expectedDay == null) continue;

      final result = JapaneseCalendarUtils.calculateLunarDatePrecise(year, month, day);
      final resultMonth = result.$1;
      final resultDay = result.$2;
      final resultIsLeap = result.$3;

      totalTests++;

      // 月日の一致チェック
      if (resultMonth != expectedMonth || resultDay != expectedDay) {
        errorCount++;
        if (errors.length < 200) {
          errors.add(
            '$year-$month-$day: 期待=${expectedMonth}月${expectedDay}日, '
            '結果=${resultMonth}月${resultDay}日 (閏=${resultIsLeap})'
          );
        }
      }

      // 閏月の整合性チェック
      // 閏N月が出現するためには、直前にN月が存在している必要がある
      if (resultIsLeap && prevMonth != null && prevIsLeap != null) {
        // 閏月の1日目の場合、直前の月は同じ月番号（非閏）の最終日であるべき
        if (resultDay == 1) {
          if (prevMonth != resultMonth || prevIsLeap == true) {
            errorCount++;
            if (errors.length < 200) {
              errors.add(
                '$year-$month-$day: 閏月異常 - 閏${resultMonth}月が出現したが、'
                '直前($prevDate)は${prevIsLeap! ? "閏" : ""}${prevMonth}月${prevDay}日'
              );
            }
          }
        }
      }

      prevMonth = resultMonth;
      prevIsLeap = resultIsLeap;
      prevDay = resultDay;
      prevDate = '$year-$month-$day';
    }

    print('\n=== 全件テスト結果 ===');
    print('総テスト数: $totalTests');
    print('エラー数: $errorCount');
    print('成功率: ${((totalTests - errorCount) / totalTests * 100).toStringAsFixed(2)}%');

    if (errors.isNotEmpty) {
      print('\n=== エラー一覧（最大200件） ===');
      for (final error in errors) {
        print(error);
      }
    }

    expect(errorCount, 0, reason: '$errorCount 件の日付が不一致');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
