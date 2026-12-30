import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/features/clock/widgets/time_converter_widget.dart';

void main() {
  group('parseEditedTime', () {
    test('半角の標準形式', () {
      expect(parseEditedTime('2040-07-01 12:00'), DateTime(2040, 7, 1, 12, 0));
    });

    test('日本語キーボードの全角入力（空白が抜けた形も）', () {
      expect(
        parseEditedTime('２０４０－０７－０１　１２：００'),
        DateTime(2040, 7, 1, 12, 0),
      );
      expect(parseEditedTime('２０４０ー０７ー０１１２：００'), DateTime(2040, 7, 1, 12));
    });

    test('スラッシュ区切りと1桁の月日時', () {
      expect(parseEditedTime('2040/7/1 9:05'), DateTime(2040, 7, 1, 9, 5));
    });

    test('ありえない日付・時刻や形の違う入力は null', () {
      for (final s in [
        '',
        '2040-02-30 12:00',
        '2040-07-01 24:00',
        '2040-07-01 12:60',
        '12:00',
        '2040-07-01',
        'abc',
      ]) {
        expect(parseEditedTime(s), isNull, reason: s);
      }
    });
  });
}
