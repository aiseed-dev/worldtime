import 'dart:math';

import 'package:flutter/material.dart';

/// ある場所・ある瞬間の空の色。
///
/// 太陽の高度から決める。上に載せる文字は白で、どの高度でも
/// コントラスト比 4.5:1 以上になる濃さにしてある（test/sky_colors_test.dart）。
///
/// iOS のウィジェット（ios/WorldClockWidget/SkyColors.swift）と同じ計算・同じ色。
/// 変更時は両方を合わせること。
@immutable
class SkyColors {
  final Color top;
  final Color bottom;

  /// 読み上げ用の呼び名（夜・明け方・昼・夕方）。色が見えなくても昼夜がわかるように使う
  final String label;

  const SkyColors({
    required this.top,
    required this.bottom,
    required this.label,
  });

  /// [altitude] は太陽の高度（度）、[rising] は南中より前か
  factory SkyColors.forAltitude(double altitude, {required bool rising}) {
    final label = altitude < -6
        ? '夜'
        : altitude > 6
        ? '昼'
        : rising
        ? '明け方'
        : '夕方';
    if (altitude <= _stops.first.$1) {
      return SkyColors(
        top: Color(_stops.first.$2),
        bottom: Color(_stops.first.$3),
        label: label,
      );
    }
    for (var i = 1; i < _stops.length; i++) {
      final (high, highTop, highBottom) = _stops[i];
      if (altitude > high) continue;
      final (low, lowTop, lowBottom) = _stops[i - 1];
      final t = (altitude - low) / (high - low);
      return SkyColors(
        top: Color.lerp(Color(lowTop), Color(highTop), t)!,
        bottom: Color.lerp(Color(lowBottom), Color(highBottom), t)!,
        label: label,
      );
    }
    return SkyColors(
      top: Color(_stops.last.$2),
      bottom: Color(_stops.last.$3),
      label: label,
    );
  }

  factory SkyColors.at({
    required DateTime time,
    required double latitude,
    required double longitude,
  }) {
    final sun = sunPosition(
      time: time,
      latitude: latitude,
      longitude: longitude,
    );
    return SkyColors.forAltitude(sun.altitude, rising: sun.rising);
  }

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [top, bottom],
  );

  /// (太陽の高度, 上の色, 下の色)
  static const List<(double, int, int)> _stops = [
    (-18, 0xFF0B1233, 0xFF18245A),
    (-10, 0xFF141B48, 0xFF2A2F66),
    (-5, 0xFF2A3773, 0xFF7A4A6E),
    (0, 0xFF35589C, 0xFFA3563F),
    (6, 0xFF37619F, 0xFF8A6A78),
    (12, 0xFF1F69AD, 0xFF2A7AB8),
    (40, 0xFF1A64A8, 0xFF2577B5),
  ];
}

/// 太陽の高度（度）と、これから昇る側（南中より前）かどうか。
///
/// 天文暦の略算式（誤差は 0.1 度ほど）。大気による浮き上がりは含まない。
({double altitude, bool rising}) sunPosition({
  required DateTime time,
  required double latitude,
  required double longitude,
}) {
  const rad = pi / 180;
  // 2000-01-01 12:00 UTC からの日数
  final d = time.millisecondsSinceEpoch / 86400000 - 10957.5;
  final anomaly = (357.529 + 0.98560028 * d) * rad;
  final eclipticLongitude =
      (280.459 +
          0.98564736 * d +
          1.915 * sin(anomaly) +
          0.020 * sin(2 * anomaly)) *
      rad;
  final obliquity = (23.439 - 0.00000036 * d) * rad;
  final declination = asin(sin(obliquity) * sin(eclipticLongitude));
  final rightAscension = atan2(
    cos(obliquity) * sin(eclipticLongitude),
    cos(eclipticLongitude),
  );
  final siderealTime = (280.46061837 + 360.98564736629 * d) * rad;
  final hourAngle = siderealTime + longitude * rad - rightAscension;
  final lat = latitude * rad;
  final altitude = asin(
    (sin(lat) * sin(declination) + cos(lat) * cos(declination) * cos(hourAngle))
        .clamp(-1.0, 1.0),
  );
  return (altitude: altitude / rad, rising: sin(hourAngle) < 0);
}
