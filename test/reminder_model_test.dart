import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/features/reminder/models/reminder.dart';

void main() {
  Reminder sample() => Reminder(
    id: 1,
    eventTimeMillis: 1000,
    name: '会議',
    memo: 'メモ',
    notifyBeforeMillis: 10 * 60 * 1000,
    notifyBeforeMillis2: 60 * 60 * 1000,
    locationIds: ['Asia/Tokyo'],
    locationNamesJa: ['東京'],
    locationNamesEn: ['Tokyo'],
    timezones: ['Asia/Tokyo'],
  );

  group('Reminder.copyWith', () {
    test('省略した項目は元の値を引き継ぐ', () {
      final copy = sample().copyWith(name: '打ち合わせ');
      expect(copy.name, '打ち合わせ');
      expect(copy.memo, 'メモ');
      expect(copy.notifyBeforeMillis, 10 * 60 * 1000);
      expect(copy.notifyBeforeMillis2, 60 * 60 * 1000);
    });

    test('null を渡すと通知とメモを消せる', () {
      final copy = sample().copyWith(
        memo: null,
        notifyBeforeMillis: null,
        notifyBeforeMillis2: null,
      );
      expect(copy.memo, isNull);
      expect(copy.notifyBeforeMillis, isNull);
      expect(copy.notifyBeforeMillis2, isNull);
      expect(copy.hasNotification, isFalse);
    });
  });
}
