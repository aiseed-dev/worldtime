import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:worldtime/features/reminder/models/reminder.dart';
import 'package:worldtime/features/reminder/screens/reminder_screen.dart';

Reminder _r(
  int id,
  int eventMillis, {
  bool onEvent = false,
  int? before,
  int? before2,
}) => Reminder(
  id: id,
  eventTimeMillis: eventMillis,
  name: 'r$id',
  notifyOnEvent: onEvent,
  notifyBeforeMillis: before,
  notifyBeforeMillis2: before2,
  locationIds: const [],
  locationNamesJa: const [],
  locationNamesEn: const [],
  timezones: const [],
);

void main() {
  setUpAll(() => initializeDateFormatting('ja'));

  const now = 1000000000000;
  const min = 60 * 1000;

  test('これからの予定は近い順で先頭、終わった予定は新しい順で後ろ', () {
    final list = [
      _r(1, now - 300 * min),
      _r(2, now + 60 * min),
      _r(3, now - 10 * min),
      _r(4, now + 5 * min),
    ];
    final (:upcoming, :past) = splitReminders(list, now);
    expect(upcoming.map((r) => r.id), [4, 2]);
    expect(past.map((r) => r.id), [3, 1]);
  });

  test('今年の日付は年なし、それ以外は年付き', () {
    final now = DateTime(2026, 12, 30);
    expect(
      formatReminderListTime(DateTime(2026, 1, 15, 9, 5), now),
      '01/15 (木) 09:05',
    );
    expect(
      formatReminderListTime(DateTime(2027, 1, 4, 18, 0), now),
      '2027/01/04 (月) 18:00',
    );
  });

  group('hasUpcomingNotification', () {
    test('10 分前通知で予定が 2 分後なら、届く通知は無い', () {
      expect(
        _r(1, now + 2 * min, before: 10 * min).hasUpcomingNotification(now),
        isFalse,
      );
    });
    test('10 分前通知で予定が 20 分後なら届く', () {
      expect(
        _r(1, now + 20 * min, before: 10 * min).hasUpcomingNotification(now),
        isTrue,
      );
    });
    test('予定の時刻の通知は、予定が未来なら届く', () {
      expect(
        _r(1, now + 2 * min, onEvent: true).hasUpcomingNotification(now),
        isTrue,
      );
    });
    test('予備通知だけが間に合う場合も届く', () {
      expect(
        _r(
          1,
          now + 2 * min,
          before: 10 * min,
          before2: 1 * min,
        ).hasUpcomingNotification(now),
        isTrue,
      );
    });
  });
}
