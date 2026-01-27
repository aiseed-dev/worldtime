// lib/features/ephemeris/utils/lunar_calendar_utils.dart
import 'dart:math';
import 'package:timezone/timezone.dart' as tz;

/// 旧暦計算ユーティリティ
///
/// 旧暦（太陰太陽暦）を計算する。
/// 入力は年月日（グレゴリオ暦）とタイムゾーン。
/// タイムゾーンによって旧暦の日付が異なる場合がある。
///
/// 原典: 高野英明氏の QREKI.AWK
/// 参考: qreki_dart (https://github.com/Anishishi/qreki-dart)
class LunarCalendarUtils {
  static const double _deg2rad = pi / 180.0;

  /// デフォルトタイムゾーン（日本）- 遅延初期化
  static tz.Location get _defaultLocation => tz.getLocation('Asia/Tokyo');

  /// 旧暦日付情報を計算
  ///
  /// [year] 西暦年
  /// [month] 月 (1-12)
  /// [day] 日 (1-31)
  /// [location] タイムゾーン（省略時は日本標準時）
  static LunarDate calculateLunarDate(
    int year,
    int month,
    int day, {
    tz.Location? location,
  }) {
    final loc = location ?? _defaultLocation;
    final result = _calculateLunarDatePrecise(year, month, day, loc);
    return LunarDate(
      month: result.$1,
      day: result.$2,
      isLeapMonth: result.$3,
    );
  }

  /// 旧暦を計算（内部実装）
  static (int month, int day, bool isLeapMonth) _calculateLunarDatePrecise(
      int year, int month, int day, tz.Location location) {
    // 指定日の正午（現地時間）のユリウス日を計算
    final localNoon = tz.TZDateTime(location, year, month, day, 12);
    final tm = _toJulianDate(localNoon);

    // タイムゾーンオフセット（日単位）
    final tzOffset = localNoon.timeZoneOffset.inHours / 24.0;

    // JDをローカル日付の通日に変換する関数
    int jdToLocalDay(double jd) => _jdToLocalDay(jd, tzOffset);

    // 直前の冬至を求める（旧暦の基準点）
    final nibun = _findWinterSolstice(tm);

    // 中気を4つ求める
    final chuki = <double>[0, 0, 0, 0];
    chuki[0] = _chukiFromJD(nibun);
    for (var i = 1; i < 4; i++) {
      chuki[i] = _chukiFromJD(chuki[i - 1] + 32);
    }

    // 朔を5つ求める
    final saku = <double>[0, 0, 0, 0, 0];
    saku[0] = _sakuFromJD(nibun);

    // 最初の朔が冬至より後なら、もう1つ前の朔を探す
    if (saku[0] > nibun) {
      saku[0] = _sakuFromJD(saku[0] - 30);
    }

    for (var i = 1; i < 5; i++) {
      saku[i] = _sakuFromJD(saku[i - 1] + 30);
      // 間隔が26日以内なら再計算
      if ((saku[i] - saku[i - 1]).abs() <= 26) {
        saku[i] = _sakuFromJD(saku[i - 1] + 35);
      }
    }

    // 閏月判定（ローカル日付で比較）
    final hasLeapMonth = jdToLocalDay(saku[4]) <= jdToLocalDay(chuki[3]);

    // 月名を設定
    // 注: 朔（新月）の日は前月の最終日。翌日が新月の1日。
    final monthData = <List<dynamic>>[];
    if (hasLeapMonth) {
      var leapFound = false;
      var monthNum = 11;

      for (var i = 0; i < 5; i++) {
        final sakuLocalDay = jdToLocalDay(saku[i]);
        final monthStartDay = sakuLocalDay + 1; // 朔の翌日が月初

        if (i == 0) {
          monthData.add([monthNum, 0, monthStartDay]);
          monthNum = (monthNum % 12) + 1;
          continue;
        }

        int? chukiIdx;
        for (var j = 0; j < 4; j++) {
          if (jdToLocalDay(chuki[j]) > sakuLocalDay) {
            if (i < 4 && jdToLocalDay(chuki[j]) < jdToLocalDay(saku[i + 1])) {
              chukiIdx = j;
            }
            break;
          }
        }

        if (!leapFound && chukiIdx == null) {
          monthData.add([monthNum, 1, monthStartDay]);
          leapFound = true;
        } else {
          monthData.add([monthNum, 0, monthStartDay]);
          monthNum = (monthNum % 12) + 1;
        }
      }
    } else {
      var monthNum = 11;
      for (var i = 0; i < 5; i++) {
        monthData.add([monthNum, 0, jdToLocalDay(saku[i]) + 1]); // 朔の翌日が月初
        monthNum = (monthNum % 12) + 1;
      }
    }

    // 対象日がどの月に属するか
    final targetDay = jdToLocalDay(tm);
    var lunarMonth = 1;
    var lunarDay = 1;
    var isLeapMonth = false;

    for (var i = 4; i >= 0; i--) {
      if (targetDay >= monthData[i][2]) {
        lunarMonth = monthData[i][0] as int;
        isLeapMonth = monthData[i][1] == 1;
        lunarDay = targetDay - (monthData[i][2] as int) + 1;
        break;
      }
    }

    if (lunarDay < 1) lunarDay = 1;
    if (lunarDay > 30) lunarDay = 30;

    return (lunarMonth, lunarDay, isLeapMonth);
  }

  /// ユリウス日（UT）をローカル日付の通日に変換
  /// [tzOffset] タイムゾーンオフセット（日単位、例: JST=9/24=0.375）
  static int _jdToLocalDay(double jd, double tzOffset) {
    // JDは正午で日が変わる
    // ローカル時間 = UT + tzOffset
    return (jd + tzOffset - 0.5).floor();
  }

  // ============================================================
  // 天文計算（内部用）
  // ============================================================

  /// ユリウス日を計算（Unix時間から）
  /// Unix epoch (1970-01-01 00:00:00 UTC) の JD は 2440587.5
  static double _toJulianDate(tz.TZDateTime date) {
    return 2440587.5 + date.millisecondsSinceEpoch / 86400000.0;
  }

  /// ユリウス世紀数を計算
  static double _toJulianCentury(double jd) {
    return (jd - 2451545.0) / 36525.0;
  }

  /// 太陽の黄経を計算
  static double _longitudeOfSun(double t) {
    double th = 0.0;
    double ang;

    final perturbations = [
      [31557.0, 161.0, 0.0004],
      [29930.0, 48.0, 0.0004],
      [2281.0, 221.0, 0.0005],
      [155.0, 118.0, 0.0005],
      [33718.0, 316.0, 0.0006],
      [9038.0, 64.0, 0.0007],
      [3035.0, 110.0, 0.0007],
      [65929.0, 45.0, 0.0007],
      [22519.0, 352.0, 0.0013],
      [45038.0, 254.0, 0.0015],
      [445267.0, 208.0, 0.0018],
      [19.0, 159.0, 0.0018],
      [32964.0, 158.0, 0.0020],
      [71998.1, 265.1, 0.0200],
    ];

    for (final entry in perturbations) {
      ang = (entry[0] * t + entry[1]) % 360.0;
      th += entry[2] * cos(_deg2rad * ang);
    }

    ang = (36000.7695 * t) % 360.0;
    ang = (ang + 280.4659) % 360.0;
    th = (th + ang) % 360.0;

    th += (0.0048 * t -
        0.0004 * cos(_deg2rad * ((35999.04 * t + 267.52) % 360.0)) -
        0.0004 * cos(_deg2rad * ((24381.68 * t + 132.87) % 360.0)));

    th += 1.9147 * cos(_deg2rad * ((35999.04 * t + 267.52) % 360.0));

    th = th % 360.0;
    if (th < 0) th += 360.0;

    return th;
  }

  /// 月の黄経を計算
  static double _longitudeOfMoon(double t) {
    double th = 0.0;
    double ang;

    final perturbations = [
      [2322131.0, 191.0, 0.0003],
      [4067.0, 70.0, 0.0003],
      [549197.0, 220.0, 0.0003],
      [1808933.0, 58.0, 0.0003],
      [349472.0, 337.0, 0.0003],
      [381404.0, 354.0, 0.0003],
      [958465.0, 340.0, 0.0003],
      [12006.0, 187.0, 0.0004],
      [39871.0, 223.0, 0.0004],
      [509131.0, 242.0, 0.0005],
      [1745069.0, 24.0, 0.0005],
      [1908795.0, 90.0, 0.0005],
      [2258267.0, 156.0, 0.0006],
      [111869.0, 38.0, 0.0006],
      [27864.0, 127.0, 0.0007],
      [485333.0, 186.0, 0.0007],
      [405201.0, 50.0, 0.0007],
      [790672.0, 114.0, 0.0007],
      [1403732.0, 98.0, 0.0008],
      [858602.0, 129.0, 0.0009],
      [1920802.0, 186.0, 0.0011],
      [1267871.0, 249.0, 0.0012],
      [1856938.0, 152.0, 0.0016],
      [401329.0, 274.0, 0.0018],
      [341337.0, 16.0, 0.0021],
      [71998.0, 85.0, 0.0021],
      [990397.0, 357.0, 0.0021],
      [818536.0, 151.0, 0.0022],
      [922466.0, 163.0, 0.0023],
      [99863.0, 122.0, 0.0024],
      [1379739.0, 17.0, 0.0026],
      [918399.0, 182.0, 0.0027],
      [1934.0, 145.0, 0.0028],
      [541062.0, 259.0, 0.0037],
      [1781068.0, 21.0, 0.0038],
      [133.0, 29.0, 0.0040],
      [1844932.0, 56.0, 0.0040],
      [1331734.0, 283.0, 0.0040],
      [481266.0, 205.0, 0.0050],
      [31932.0, 107.0, 0.0052],
      [926533.0, 323.0, 0.0068],
      [449334.0, 188.0, 0.0079],
      [826671.0, 111.0, 0.0085],
      [1431597.0, 315.0, 0.0100],
      [68597.0, 341.0, 0.0107],
      [1303870.0, 246.0, 0.0110],
      [513198.0, 222.0, 0.0125],
      [445267.0, 27.0, 0.0148],
      [441199.0, 47.0, 0.0163],
      [854535.0, 148.0, 0.0200],
      [377336.0, 13.0, 0.0206],
      [63864.0, 124.0, 0.0267],
      [966404.0, 276.0, 0.0282],
      [35999.0, 87.0, 0.0348],
      [954397.0, 179.0, 0.0559],
      [890534.0, 145.0, 0.0685],
      [413335.0, 10.0, 0.0758],
      [477199.0, 222.0, 0.0795],
      [44298.0, 0.0, 0.1000],
      [1367733.0, 280.0, 0.1054],
      [377336.0, 13.0, 0.1233],
      [63864.0, 124.0, 0.1265],
      [966404.0, 276.0, 0.1533],
      [35999.0, 87.0, 0.1753],
      [954397.0, 179.0, 0.2136],
      [890534.0, 145.0, 0.2316],
      [413335.0, 10.0, 0.3106],
      [477199.0, 222.0, 0.5512],
      [477198.868, 44.963, 6.2888],
    ];

    for (final entry in perturbations) {
      ang = (entry[0] * t + entry[1]) % 360.0;
      th += entry[2] * cos(_deg2rad * ang);
    }

    ang = (481267.8809 * t) % 360.0;
    ang = (ang + 218.3162) % 360.0;
    th = (th + ang) % 360.0;

    if (th < 0) th += 360.0;

    return th;
  }

  /// 朔（新月）を求める（UTで計算）
  static double _sakuFromJD(double tm) {
    double tm1 = (tm - 2451545.0).floorToDouble();
    double tm2 = tm - 2451545.0 - tm1;

    for (var i = 0; i < 30; i++) {
      final t = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
      final sunLong = _longitudeOfSun(t);
      final moonLong = _longitudeOfMoon(t);

      var deltaRm = moonLong - sunLong;

      if (moonLong < 20 && sunLong > 340) {
        deltaRm += 360.0;
      } else if (sunLong < 20 && moonLong > 340) {
        deltaRm -= 360.0;
      }

      if ((deltaRm).abs() <= 0.00001) {
        break;
      }

      final correction = deltaRm * 29.530589 / 360.0;
      tm2 -= correction;

      if (tm2 < 0) {
        tm2 += 1;
        tm1 -= 1;
      }

      if (i == 15) {
        tm1 = (tm - 2451545.0 - 26).floorToDouble();
        tm2 = tm - 2451545.0 - tm1;
      }
    }

    return tm1 + tm2 + 2451545.0;
  }

  /// 中気を求める（UTで計算）
  static double _chukiFromJD(double tm) {
    double tm1 = (tm - 2451545.0).floorToDouble();
    double tm2 = tm - 2451545.0 - tm1;

    final t = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
    var sunLong = _longitudeOfSun(t);

    var targetLong = 30.0 * ((sunLong / 30.0).floor() + 1);

    for (var i = 0; i < 30; i++) {
      final t2 = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
      sunLong = _longitudeOfSun(t2);

      var delta = targetLong - sunLong;

      if (targetLong == 360 && sunLong < 20) {
        delta = -sunLong;
      }
      if (targetLong == 0 && sunLong > 340) {
        delta = 360 - sunLong;
      }

      if (delta.abs() <= 0.00001) {
        break;
      }

      final correction = delta;
      tm2 += correction;

      if (tm2 > 1) {
        tm2 -= 1;
        tm1 += 1;
      }
    }

    return tm1 + tm2 + 2451545.0;
  }

  /// 冬至を求める（UTで計算）
  static double _findWinterSolstice(double tm) {
    double tm1 = (tm - 2451545.0).floorToDouble();
    double tm2 = tm - 2451545.0 - tm1;

    final t = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
    var sunLong = _longitudeOfSun(t);

    const targetLong = 270.0;

    double daysBack;
    if (sunLong >= 270) {
      daysBack = (sunLong - 270) / 0.9856;
    } else {
      daysBack = (sunLong + 90) / 0.9856;
    }

    tm2 -= daysBack;
    while (tm2 < 0) {
      tm2 += 1;
      tm1 -= 1;
    }
    while (tm2 > 1) {
      tm2 -= 1;
      tm1 += 1;
    }

    for (var i = 0; i < 30; i++) {
      final t2 = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
      sunLong = _longitudeOfSun(t2);

      var delta = sunLong - targetLong;

      if (delta > 180) delta -= 360;
      if (delta < -180) delta += 360;

      if (delta.abs() <= 0.00001) {
        break;
      }

      tm2 -= delta / 0.9856;

      while (tm2 < 0) {
        tm2 += 1;
        tm1 -= 1;
      }
      while (tm2 > 1) {
        tm2 -= 1;
        tm1 += 1;
      }
    }

    return tm1 + tm2 + 2451545.0;
  }
}

/// 旧暦日付
class LunarDate {
  final int month;
  final int day;
  final bool isLeapMonth;

  const LunarDate({
    required this.month,
    required this.day,
    required this.isLeapMonth,
  });

  /// 表示用文字列（例: "十二月九日"、"閏十一月一日"）
  String get displayString {
    const monthNames = [
      '',
      '正月',
      '二月',
      '三月',
      '四月',
      '五月',
      '六月',
      '七月',
      '八月',
      '九月',
      '十月',
      '十一月',
      '十二月'
    ];

    const dayNames = [
      '',
      '一日',
      '二日',
      '三日',
      '四日',
      '五日',
      '六日',
      '七日',
      '八日',
      '九日',
      '十日',
      '十一日',
      '十二日',
      '十三日',
      '十四日',
      '十五日',
      '十六日',
      '十七日',
      '十八日',
      '十九日',
      '二十日',
      '廿一日',
      '廿二日',
      '廿三日',
      '廿四日',
      '廿五日',
      '廿六日',
      '廿七日',
      '廿八日',
      '廿九日',
      '三十日'
    ];

    final prefix = isLeapMonth ? '閏' : '';
    return '$prefix${monthNames[month]}${dayNames[day]}';
  }

  @override
  String toString() => displayString;
}
