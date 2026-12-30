import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/features/location/widgets/name_row_extents.dart';
import 'package:worldtime/features/location/widgets/search_field_decoration.dart';
import 'package:worldtime/features/location/widgets/section_index_bar.dart';
import 'package:worldtime/shared/utils/search_text_utils.dart';

const _kana = [
  'ア', 'イ', 'ウ', 'エ', 'オ', 'カ', 'キ', 'ク', 'ケ', 'コ', //
  'サ', 'シ', 'ス', 'セ', 'ソ', 'タ', 'チ', 'ツ', 'テ', 'ト',
  'ナ', 'ニ', 'ヌ', 'ネ', 'ノ', 'ハ', 'ヒ', 'フ', 'ヘ', 'ホ',
  'マ', 'ミ', 'ム', 'メ', 'モ', 'ヤ', 'ユ', 'ヨ',
  'ラ', 'リ', 'ル', 'レ', 'ロ', 'ワ', 'ヲ', 'ン', '漢字',
];

void main() {
  group('normalizeForSearch', () {
    test('ひらがなでもカタカナの名前に一致する', () {
      expect(normalizeForSearch('ぱり'), normalizeForSearch('パリ'));
      expect(normalizeForSearch('ゔぇ'), 'ヴェ');
    });
    test('大文字・全角英字・前後の空白をそろえる', () {
      expect(normalizeForSearch(' ＰＡris　'), 'paris');
    });
    test('漢字・長音はそのまま', () {
      expect(normalizeForSearch('東京ー'), '東京ー');
    });
  });

  group('visibleSectionIndexes', () {
    test('高さが足りれば全部出す', () {
      expect(visibleSectionIndexes(_kana, 600).length, _kana.length);
    });
    test('足りなければ各行の先頭に間引き、重ならない', () {
      final shown = visibleSectionIndexes(_kana, 250);
      final names = [for (final i in shown) _kana[i]];
      expect(names, containsAll(['ア', 'カ', 'サ', 'タ', 'ナ', 'ハ', 'マ']));
      expect(names, isNot(contains('イ')));
      final positions = [for (final i in shown) i * 250 / _kana.length];
      for (var i = 1; i < positions.length; i++) {
        expect(positions[i] - positions[i - 1], greaterThanOrEqualTo(14));
      }
    });
    test('高さがなければ何も出さない', () {
      expect(visibleSectionIndexes(_kana, -10), isEmpty);
    });
  });

  testWidgets('低い高さでも見出しバーがはみ出さず、隠れた見出しも選べる', (tester) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 250,
            child: SectionIndexBar(
              sections: _kana,
              isDark: true,
              onSectionTap: tapped.add,
              onDragUpdate: (_, _) {},
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('ア'), findsOneWidget);
    expect(find.text('イ'), findsNothing);
    await tester.tapAt(const Offset(20, 8 + 234 / 47 * 1.5));
    expect(tapped, ['イ']);
  });

  test('長い名前の行だけ高くなる', () {
    const style = TextStyle(fontSize: 16, height: 1.5);
    final extents = NameRowExtents(baseExtent: 96).compute(
      rows: const [
        (title: 'パリ', secondary: ''),
        (title: 'バイーア（サルバドール）', secondary: ''),
      ],
      width: 160,
      textScale: 1.2,
      titleStyle: style,
    );
    expect(extents[0], 96);
    expect(extents[1], closeTo(96 + 16 * 1.5 * 1.2, 1));
  });

  testWidgets('文字を大きくしても検索欄が AppBar に収まる', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: Scaffold(
            appBar: AppBar(
              title: TextField(
                decoration: searchFieldDecoration(
                  hintText: '都市を検索...',
                  isDark: true,
                ),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(TextField)).height,
      lessThanOrEqualTo(56),
    );
  });
}
