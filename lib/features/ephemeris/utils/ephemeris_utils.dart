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

  const SunTimesData({
    this.sunrise,
    this.sunset,
    this.dayLength,
    this.civilDawn,
    this.civilDusk,
  });

  /// 極夜かどうか
  bool get isPolarNight => sunrise == null && sunset == null && dayLength == Duration.zero;

  /// 白夜かどうか
  bool get isMidnightSun => sunrise == null && sunset == null && dayLength != Duration.zero;
}

/// 暦計算ユーティリティ
class EphemerisUtils {
  /// 月齢を計算
  static MoonPhaseData calculateMoonPhase(DateTime date) {
    // 基準日: 2000年1月6日 18:14 UTC（新月）
    final baseNewMoon = DateTime.utc(2000, 1, 6, 18, 14);

    // 朔望月（新月から次の新月までの平均日数）
    const synodicMonth = 29.530588853;

    // 基準日からの日数
    final daysSinceBase = date.toUtc().difference(baseNewMoon).inSeconds / 86400.0;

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
  static List<(DateTime, String, String)> getUpcomingMoonPhases(DateTime from, int count) {
    final phases = <(DateTime, String, String)>[];
    const synodicMonth = 29.530588853;
    final baseNewMoon = DateTime.utc(2000, 1, 6, 18, 14);

    // 現在の月齢を計算
    final daysSinceBase = from.toUtc().difference(baseNewMoon).inSeconds / 86400.0;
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
    while (phases.length < count) {
      for (final (targetAge, name, emoji) in phaseAges) {
        double daysUntil = targetAge - currentAge;
        if (daysUntil <= 0) daysUntil += synodicMonth;

        final phaseDate = searchDate.add(Duration(hours: (daysUntil * 24).round()));
        if (phaseDate.isAfter(from) && phases.length < count) {
          // 重複チェック
          if (phases.isEmpty ||
              phaseDate.difference(phases.last.$1).inHours.abs() > 12) {
            phases.add((phaseDate, name, emoji));
          }
        }
      }
      searchDate = searchDate.add(Duration(days: 30));
      currentAge = 0;
    }

    phases.sort((a, b) => a.$1.compareTo(b.$1));
    return phases.take(count).toList();
  }

  /// 1ヶ月分の暦データを生成
  static List<DailyEphemeris> getMonthlyEphemeris({
    required int year,
    required int month,
    required double latitude,
    required double longitude,
    required String timezone,
  }) {
    final result = <DailyEphemeris>[];
    final daysInMonth = DateTime(year, month + 1, 0).day;

    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final moonPhase = calculateMoonPhase(date);

      result.add(DailyEphemeris(
        date: date,
        moonPhase: moonPhase,
        // 日の出/日の入りはsolar_calculatorで計算（後で追加）
      ));
    }

    return result;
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
