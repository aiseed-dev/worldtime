import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:worldtime/features/clock/widgets/analog_clock_widget.dart';
import 'package:worldtime/features/clock/widgets/digital_clock_widget.dart';
import 'package:worldtime/features/clock/widgets/timezone_header_widget.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';

/// 幅の判定を実際の字形で確かめるため、Flutter に付いている Roboto を読む
Future<void> _loadRoboto() async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final name in ['Regular', 'Medium', 'Bold', 'Light']) {
    final bytes = File('$dir/Roboto-$name.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

FavoriteData _place(String name, String nameEn, String timezone) =>
    FavoriteData(
      id: nameEn,
      name: name,
      nameEn: nameEn,
      timezone: timezone,
      latitude: 40,
      longitude: 20,
    );

Future<void> _pump(
  WidgetTester tester,
  double width,
  FavoriteData place,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: 'Roboto'),
      home: Scaffold(
        body: SingleChildScrollView(
          child: TimezoneHeaderWidget(location: place),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(() async {
    tzdata.initializeTimeZones();
    await initializeDateFormatting('ja_JP', null);
    await _loadRoboto();
  });

  test('横に置く時計は、空いた幅に合わせて小さくし、狭すぎれば下に置く', () {
    expect(analogClockSizeBeside(maxWidth: 331, textWidth: 161), 140);
    expect(analogClockSizeBeside(maxWidth: 280, textWidth: 161), 103);
    expect(analogClockSizeBeside(maxWidth: 240, textWidth: 161), isNull);
  });

  final newYork = _place('ニューヨーク', 'New York', 'America/New_York');
  for (final width in [360.0, 390.0, 411.0, 430.0, 599.0]) {
    testWidgets('幅 ${width.toInt()} では、アナログ時計が時刻の横に並ぶ', (tester) async {
      await _pump(tester, width, newYork);
      final digital = tester.getRect(find.byType(DigitalClockWidget));
      final analog = tester.getRect(find.byType(AnalogClockWidget));
      expect(analog.left, greaterThan(digital.right));
      expect(analog.top, lessThan(digital.bottom));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('幅 320 では、アナログ時計を下に置く', (tester) async {
    await _pump(tester, 320, newYork);
    final digital = tester.getRect(find.byType(DigitalClockWidget));
    final analog = tester.getRect(find.byType(AnalogClockWidget));
    expect(analog.top, greaterThan(digital.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('長い英語名は折り返し、はみ出さない', (tester) async {
    await _pump(
      tester,
      360,
      _place('ペトロパブロフスク・カムチャツキー', 'Petropavlovsk-Kamchatsky', 'Asia/Kamchatka'),
    );
    final name = tester.getRect(find.text('Petropavlovsk-Kamchatsky'));
    final analog = tester.getRect(find.byType(AnalogClockWidget));
    expect(name.right, lessThanOrEqualTo(analog.left));
    expect(tester.takeException(), isNull);
  });
}
