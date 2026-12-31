import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/core/theme/app_theme.dart';
import 'package:worldtime/core/theme/sky_colors.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';
import 'package:worldtime/shared/widgets/timezone_label.dart';

import 'package:timezone/data/latest.dart' as tzdata;

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  test('同じ AST でも、夏時間のある地域とない地域を区別する', () {
    final winter = DateTime.utc(2027, 1, 15).millisecondsSinceEpoch;
    final summer = DateTime.utc(2027, 7, 15).millisecondsSinceEpoch;

    final puertoRico = getTimezoneDisplayInfo('America/Puerto_Rico', winter);
    final halifax = getTimezoneDisplayInfo('America/Halifax', winter);
    expect(puertoRico.utcOffsetText, 'AST UTC-04');
    expect(halifax.utcOffsetText, 'AST UTC-04');
    expect(puertoRico.kind, ZoneTimeKind.standard);
    expect(halifax.kind, ZoneTimeKind.standardWithDaylight);

    expect(
      getTimezoneDisplayInfo('America/Halifax', summer).kind,
      ZoneTimeKind.daylight,
    );
    // 南半球は 1 月が夏時間
    expect(
      getTimezoneDisplayInfo('Australia/Sydney', winter).kind,
      ZoneTimeKind.daylight,
    );
  });

  test('3 つの色が、どの背景でも 4.5:1 以上で読める', () {
    for (final kind in ZoneTimeKind.values) {
      final onDark = TimezoneLabel.colorOf(kind, onDark: true);
      final onLight = TimezoneLabel.colorOf(kind, onDark: false);
      if (onDark == null || onLight == null) continue; // 普通の文字と同じ色

      for (final row in [Colors.white, AppTheme.currentRowLight]) {
        expect(contrast(onLight, row), greaterThanOrEqualTo(4.5));
      }
      for (final row in [const Color(0xFF1C1C1E), AppTheme.currentRowDark]) {
        expect(contrast(onDark, row), greaterThanOrEqualTo(4.5));
      }
      for (var altitude = -90.0; altitude <= 90; altitude += 0.25) {
        final sky = SkyColors.forAltitude(altitude, rising: true);
        for (var t = 0.0; t <= 1; t += 0.1) {
          final backing = Color.alphaBlend(
            TimezoneLabel.skyBacking,
            Color.lerp(sky.top, sky.bottom, t)!,
          );
          expect(contrast(onDark, backing), greaterThanOrEqualTo(4.5));
        }
      }
    }
  });

  testWidgets('狭い所では「夏時間」と出さず、読み上げでは伝える', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TimezoneLabel(
            text: 'AEDT UTC+11',
            kind: ZoneTimeKind.daylight,
            onSky: true,
          ),
        ),
      ),
    );
    expect(find.text('AEDT UTC+11'), findsOneWidget);
    expect(find.textContaining('夏時間'), findsNothing);
    expect(find.bySemanticsLabel('AEDT UTC+11、夏時間'), findsOneWidget);

    // 余裕のある画面では言葉も書く
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TimezoneLabel(
            text: 'EST UTC-05',
            kind: ZoneTimeKind.standardWithDaylight,
            showName: true,
          ),
        ),
      ),
    );
    expect(find.text('EST UTC-05 標準時間'), findsOneWidget);
  });
}
