import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/core/theme/sky_colors.dart';
import 'package:worldtime/features/ephemeris/utils/ephemeris_utils.dart';

void main() {
  test('どの高度の空でも、白い文字のコントラスト比が 4.5 以上', () {
    for (var altitude = -90.0; altitude <= 90; altitude += 0.25) {
      final sky = SkyColors.forAltitude(altitude, rising: true);
      for (var t = 0.0; t <= 1; t += 0.1) {
        final color = Color.lerp(sky.top, sky.bottom, t)!;
        expect(
          1.05 / (color.computeLuminance() + 0.05),
          greaterThanOrEqualTo(4.5),
          reason: '高度 $altitude',
        );
      }
    }
  });

  test('太陽の高度が、太陽と月の画面の日の出・日の入り・南中と合う', () {
    const places = [
      (35.68, 139.69), // 東京
      (40.71, -74.01), // ニューヨーク
      (-33.87, 151.21), // シドニー
    ];
    for (final (lat, lon) in places) {
      for (final month in [3, 6, 9, 12]) {
        final date = DateTime.utc(2026, month, 21);
        final sun = EphemerisUtils.calculateSunTimes(
          date: date,
          latitude: lat,
          longitude: lon,
        );
        ({double altitude, bool rising}) at(DateTime time) =>
            sunPosition(time: time, latitude: lat, longitude: lon);

        final rise = at(sun.sunrise!);
        final set = at(sun.sunset!);
        // 日の出・日の入りは、大気の屈折と太陽の半径の分だけ地平線より下
        expect(rise.altitude, closeTo(-0.83, 0.6));
        expect(set.altitude, closeTo(-0.83, 0.6));
        expect(rise.rising, isTrue);
        expect(set.rising, isFalse);

        final noon = date.add(
          Duration(seconds: (sun.solarNoon! * 3600).round()),
        );
        expect(at(noon).altitude, closeTo(sun.noonElevation!, 0.6));
      }
    }
  });

  test('昼と夜の呼び名', () {
    SkyColors tokyo(int utcHour) => SkyColors.at(
      time: DateTime.utc(2026, 12, 30, utcHour),
      latitude: 35.68,
      longitude: 139.69,
    );
    expect(tokyo(12).label, '夜'); // 21 時
    expect(tokyo(3).label, '昼'); // 12 時
    expect(SkyColors.forAltitude(0, rising: true).label, '明け方');
    expect(SkyColors.forAltitude(0, rising: false).label, '夕方');
  });

  test('iOS のウィジェットが同じ色を使う', () {
    final hex = RegExp('0x(?:FF)?([0-9A-F]{6})');
    List<String> colors(String path, String from) {
      final source = File(path).readAsStringSync();
      return hex
          .allMatches(source.substring(source.indexOf(from)))
          .map((m) => m[1]!)
          .toList();
    }

    final app = colors('lib/core/theme/sky_colors.dart', '_stops = [');
    expect(app, hasLength(14));
    expect(colors('ios/WorldClockWidget/SkyColors.swift', 'let stops: ['), app);
  });
}
