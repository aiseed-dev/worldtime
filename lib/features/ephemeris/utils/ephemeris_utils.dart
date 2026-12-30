// lib/features/ephemeris/utils/ephemeris_utils.dart
import 'dart:math';

/// 月齢データ
class MoonPhaseData {
  final double age; // 月齢（0-29.5）
  final String phaseName; // 月相名
  final String phaseNameEn; // 月相名（英語）
  final String emoji; // 月の絵文字
  final double illumination; // 輝面比（0-1）

  const MoonPhaseData({
    required this.age,
    required this.phaseName,
    required this.phaseNameEn,
    required this.emoji,
    required this.illumination,
  });
}

/// 日の出/日の入りデータ
class SunTimesData {
  final DateTime? sunrise;
  final DateTime? sunset;
  final Duration? dayLength;
  final DateTime? civilDawn; // 市民薄明開始
  final DateTime? civilDusk; // 市民薄明終了
  final double? solarNoon; // 南中時刻（時間）
  final double? noonElevation; // 南中高度

  const SunTimesData({
    this.sunrise,
    this.sunset,
    this.dayLength,
    this.civilDawn,
    this.civilDusk,
    this.solarNoon,
    this.noonElevation,
  });

  /// 極夜かどうか
  bool get isPolarNight =>
      sunrise == null && sunset == null && dayLength == Duration.zero;

  /// 白夜かどうか
  bool get isMidnightSun =>
      sunrise == null && sunset == null && dayLength != Duration.zero;
}

/// 暦計算ユーティリティ（NOAAアルゴリズム使用）
class EphemerisUtils {
  static const double _deg2rad = pi / 180.0;
  static const double _rad2deg = 180.0 / pi;

  /// 日の出/日の入り時刻を計算（NOAAアルゴリズム）
  ///
  /// [elevation] 標高（メートル）を指定すると、地平線の俯角を補正します。
  /// 標高が高いほど日の出が早く、日の入りが遅くなります。
  static SunTimesData calculateSunTimes({
    required DateTime date,
    required double latitude,
    required double longitude,
    double? elevation,
    double zenith = 90.833, // 標準: 90°50' (大気屈折補正込み)
  }) {
    try {
      // 緯度の範囲を制限（-89.9〜89.9度、極点付近での0除算を防止）
      final clampedLatitude = latitude.clamp(-89.9, 89.9);

      // 標高による天頂角の補正
      // 俯角 = 0.0353 × √(標高m) 度
      // 観測者が高いほど地平線が下がり、太陽はより低い位置（天頂角が大きい位置）で
      // 見え始める/見えなくなるため、天頂角に俯角を加える。
      double adjustedZenith = zenith;
      if (elevation != null && elevation > 0) {
        final dipAngle = 0.0353 * sqrt(elevation);
        adjustedZenith = zenith + dipAngle;
      }

      // ユリウス日を計算
      final jd = _toJulianDate(date);
      final jc = (jd - 2451545.0) / 36525.0; // ユリウス世紀

      // 太陽の幾何学的平均黄経
      final geomMeanLongSun =
          (280.46646 + jc * (36000.76983 + 0.0003032 * jc)) % 360;

      // 太陽の幾何学的平均近点角
      final geomMeanAnomSun =
          357.52911 + jc * (35999.05029 - 0.0001537 * jc);

      // 地球の軌道離心率
      final eccentEarthOrbit =
          0.016708634 - jc * (0.000042037 + 0.0000001267 * jc);

      // 太陽の中心方程式
      final sunEqOfCtr = sin(_deg2rad * geomMeanAnomSun) *
              (1.914602 - jc * (0.004817 + 0.000014 * jc)) +
          sin(_deg2rad * 2 * geomMeanAnomSun) * (0.019993 - 0.000101 * jc) +
          sin(_deg2rad * 3 * geomMeanAnomSun) * 0.000289;

      // 太陽の真黄経
      final sunTrueLong = geomMeanLongSun + sunEqOfCtr;

      // 太陽の視黄経
      final sunAppLong = sunTrueLong -
          0.00569 -
          0.00478 * sin(_deg2rad * (125.04 - 1934.136 * jc));

      // 黄道傾斜角
      final meanObliqEcliptic = 23 +
          (26 +
                  ((21.448 -
                          jc *
                              (46.8150 +
                                  jc * (0.00059 - jc * 0.001813)))) /
                      60) /
              60;
      final obliqCorr = meanObliqEcliptic +
          0.00256 * cos(_deg2rad * (125.04 - 1934.136 * jc));

      // 太陽の赤緯
      final sinSunDeclin =
          sin(_deg2rad * obliqCorr) * sin(_deg2rad * sunAppLong);
      // asinの引数を-1〜1に制限
      final sunDeclin = _rad2deg * asin(sinSunDeclin.clamp(-1.0, 1.0));

      // 均時差（分）
      final varY =
          tan(_deg2rad * obliqCorr / 2) * tan(_deg2rad * obliqCorr / 2);
      final eqOfTime = 4 *
          _rad2deg *
          (varY * sin(2 * _deg2rad * geomMeanLongSun) -
              2 * eccentEarthOrbit * sin(_deg2rad * geomMeanAnomSun) +
              4 *
                  eccentEarthOrbit *
                  varY *
                  sin(_deg2rad * geomMeanAnomSun) *
                  cos(2 * _deg2rad * geomMeanLongSun) -
              0.5 * varY * varY * sin(4 * _deg2rad * geomMeanLongSun) -
              1.25 *
                  eccentEarthOrbit *
                  eccentEarthOrbit *
                  sin(2 * _deg2rad * geomMeanAnomSun));

      // 日の出/日の入り時角の計算
      final cosLatitude = cos(_deg2rad * clampedLatitude);
      final cosSunDeclin = cos(_deg2rad * sunDeclin);

      // 0除算防止
      if (cosLatitude.abs() < 0.0001 || cosSunDeclin.abs() < 0.0001) {
        return const SunTimesData(dayLength: Duration.zero);
      }

      final cosHourAngle = (cos(_deg2rad * adjustedZenith) / (cosLatitude * cosSunDeclin)) -
          tan(_deg2rad * clampedLatitude) * tan(_deg2rad * sunDeclin);

      // 南中時刻（UTC分）
      final solarNoonMinutes = (720 - 4 * longitude - eqOfTime);
      final solarNoonHours = solarNoonMinutes / 60;

      // 南中高度
      final noonElevation = 90 - (clampedLatitude - sunDeclin).abs();

      // 極夜・白夜チェック
      if (cosHourAngle > 1 || cosHourAngle.isNaN) {
        // 極夜（太陽が昇らない）
        return SunTimesData(
          dayLength: Duration.zero,
          solarNoon: solarNoonHours,
          noonElevation: noonElevation,
        );
      } else if (cosHourAngle < -1) {
        // 白夜（太陽が沈まない）
        return SunTimesData(
          dayLength: const Duration(hours: 24),
          solarNoon: solarNoonHours,
          noonElevation: noonElevation,
        );
      }

      final hourAngle = _rad2deg * acos(cosHourAngle.clamp(-1.0, 1.0));

      // 日の出時刻（UTC分）
      final sunriseMinutes = solarNoonMinutes - hourAngle * 4;
      // 日の入り時刻（UTC分）
      final sunsetMinutes = solarNoonMinutes + hourAngle * 4;

      // UTCのDateTime変換（時刻が0-24の範囲に収まるよう調整）
      final baseDate = DateTime.utc(date.year, date.month, date.day);
      final sunrise = _minutesToDateTime(baseDate, sunriseMinutes);
      final sunset = _minutesToDateTime(baseDate, sunsetMinutes);

      final dayLength = sunset.difference(sunrise);

      // 市民薄明を計算（太陽高度-6°）
      const civilZenith = 96.0;
      final cosCivilHourAngle =
          (cos(_deg2rad * civilZenith) / (cosLatitude * cosSunDeclin)) -
              tan(_deg2rad * clampedLatitude) * tan(_deg2rad * sunDeclin);

      DateTime? civilDawn;
      DateTime? civilDusk;
      if (cosCivilHourAngle >= -1 && cosCivilHourAngle <= 1) {
        final civilHourAngle = _rad2deg * acos(cosCivilHourAngle);
        final civilDawnMinutes = solarNoonMinutes - civilHourAngle * 4;
        final civilDuskMinutes = solarNoonMinutes + civilHourAngle * 4;
        civilDawn = _minutesToDateTime(baseDate, civilDawnMinutes);
        civilDusk = _minutesToDateTime(baseDate, civilDuskMinutes);
      }

      return SunTimesData(
        sunrise: sunrise,
        sunset: sunset,
        dayLength: dayLength,
        civilDawn: civilDawn,
        civilDusk: civilDusk,
        solarNoon: solarNoonHours,
        noonElevation: noonElevation,
      );
    } catch (e) {
      // エラー時はデフォルト値を返す
      return const SunTimesData();
    }
  }

  /// 分からDateTimeに変換（日付跨ぎ対応）
  static DateTime _minutesToDateTime(DateTime baseDate, double minutes) {
    // 経度によっては負や1440超になる（UTC基準で前日/翌日にかかる）ため、
    // 折り返さずにそのまま加算して正しい絶対時刻を返す。
    // 0-1440に正規化すると東経の日の出が同日UTC夜に化けて昼の長さが負になる
    return baseDate.add(Duration(minutes: minutes.round()));
  }

  /// ユリウス日を計算
  ///
  /// 下の式の整数部は、その日の正午（UTC）のユリウス通日になる。
  /// そのため時刻は UTC で、正午からの差（hour - 12）を加える。
  static double _toJulianDate(DateTime date) {
    final utc = date.toUtc();
    final y = utc.year;
    final m = utc.month;
    final d = utc.day + (utc.hour - 12 + utc.minute / 60.0) / 24.0;

    final a = (14 - m) ~/ 12;
    final yy = y + 4800 - a;
    final mm = m + 12 * a - 3;

    return d +
        ((153 * mm + 2) ~/ 5) +
        365 * yy +
        (yy ~/ 4) -
        (yy ~/ 100) +
        (yy ~/ 400) -
        32045;
  }

  /// 月齢を計算
  static MoonPhaseData calculateMoonPhase(DateTime date) {
    // 基準日: 2000年1月6日 18:14 UTC（新月）
    final baseNewMoon = DateTime.utc(2000, 1, 6, 18, 14);

    // 朔望月（新月から次の新月までの平均日数）
    const synodicMonth = 29.530588853;

    // 基準日からの日数
    final daysSinceBase =
        date.toUtc().difference(baseNewMoon).inSeconds / 86400.0;

    // 月齢（0〜29.5の範囲に正規化）
    double age = daysSinceBase % synodicMonth;
    if (age < 0) age += synodicMonth;

    // 輝面比を計算（0=新月、0.5=上弦/下弦、1=満月）
    final illumination = (1 - cos(2 * pi * age / synodicMonth)) / 2;

    // 月相を判定
    final (phaseName, phaseNameEn, emoji) = _getMoonPhaseName(age);

    return MoonPhaseData(
      age: age,
      phaseName: phaseName,
      phaseNameEn: phaseNameEn,
      emoji: emoji,
      illumination: illumination,
    );
  }

  /// 月相名を取得
  static (String, String, String) _getMoonPhaseName(double age) {
    if (age < 1.85) {
      return ('新月', 'New Moon', '🌑');
    } else if (age < 5.53) {
      return ('三日月', 'Waxing Crescent', '🌒');
    } else if (age < 9.22) {
      return ('上弦の月', 'First Quarter', '🌓');
    } else if (age < 12.91) {
      return ('十三夜月', 'Waxing Gibbous', '🌔');
    } else if (age < 16.61) {
      return ('満月', 'Full Moon', '🌕');
    } else if (age < 20.30) {
      return ('十八夜月', 'Waning Gibbous', '🌖');
    } else if (age < 23.99) {
      return ('下弦の月', 'Last Quarter', '🌗');
    } else if (age < 27.68) {
      return ('二十六夜月', 'Waning Crescent', '🌘');
    } else {
      return ('新月', 'New Moon', '🌑');
    }
  }

  /// 次の月相イベントを取得
  static List<(DateTime, String, String)> getUpcomingMoonPhases(
      DateTime from, int count) {
    final phases = <(DateTime, String, String)>[];
    const synodicMonth = 29.530588853;
    final baseNewMoon = DateTime.utc(2000, 1, 6, 18, 14);

    // 現在の月齢を計算
    final daysSinceBase =
        from.toUtc().difference(baseNewMoon).inSeconds / 86400.0;
    double currentAge = daysSinceBase % synodicMonth;
    if (currentAge < 0) currentAge += synodicMonth;

    // 次の各月相までの日数を計算
    final phaseAges = [
      (0.0, '新月', '🌑'),
      (7.38, '上弦', '🌓'),
      (14.77, '満月', '🌕'),
      (22.15, '下弦', '🌗'),
    ];

    var searchDate = from;
    var iterations = 0;
    const maxIterations = 10; // 無限ループ防止

    while (phases.length < count && iterations < maxIterations) {
      iterations++;
      for (final (targetAge, name, emoji) in phaseAges) {
        double daysUntil = targetAge - currentAge;
        if (daysUntil <= 0) daysUntil += synodicMonth;

        final phaseDate =
            searchDate.add(Duration(hours: (daysUntil * 24).round()));
        if (phaseDate.isAfter(from) && phases.length < count) {
          // 重複チェック
          if (phases.isEmpty ||
              phaseDate.difference(phases.last.$1).inHours.abs() > 12) {
            phases.add((phaseDate, name, emoji));
          }
        }
      }
      searchDate = searchDate.add(const Duration(days: 30));
      // 新しい探索起点での実際の月齢を再計算する（0扱いにすると位相がずれる）
      final newDaysSinceBase =
          searchDate.toUtc().difference(baseNewMoon).inSeconds / 86400.0;
      currentAge = newDaysSinceBase % synodicMonth;
      if (currentAge < 0) currentAge += synodicMonth;
    }

    phases.sort((a, b) => a.$1.compareTo(b.$1));
    return phases.take(count).toList();
  }
}

/// 1日分の暦データ
class DailyEphemeris {
  final DateTime date;
  final MoonPhaseData moonPhase;
  final SunTimesData? sunTimes;

  const DailyEphemeris({
    required this.date,
    required this.moonPhase,
    this.sunTimes,
  });
}
