// assets/timezone/latest_all.tzf（scripts/update_tzdata.sh で生成）の検証

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:timezone/src/tools.dart' show filterTimeZoneData;
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/core/services/timezone_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await TimezoneDatabase.initialize();
  });

  Duration offsetAt(String zone, DateTime utc) =>
      tz.TZDateTime.from(utc, tz.getLocation(zone)).timeZoneOffset;

  test('asset が存在し、バージョンが記録されている', () {
    expect(File(TimezoneDatabase.assetPath).existsSync(), isTrue);
    final version = File('assets/timezone/VERSION').readAsStringSync().trim();
    expect(version, matches(RegExp(r'^\d{4}[a-z]$')));
    expect(TimezoneDatabase.version, version);
  });

  test('主要な地点が読み込める', () {
    for (final zone in [
      'Asia/Tokyo',
      'America/New_York',
      'Europe/London',
      'Australia/Sydney',
      'America/Havana',
      'America/Winnipeg',
    ]) {
      expect(() => tz.getLocation(zone), returnsNormally, reason: zone);
    }
    expect(
      offsetAt('Asia/Tokyo', DateTime.utc(2026, 1, 1)),
      const Duration(hours: 9),
    );
  });

  // tzdata 2026e: マニトバ州は 2026-11-01 から通年 -05 (EST)
  test('America/Winnipeg は 2026年11月以降も -05', () {
    expect(
      offsetAt('America/Winnipeg', DateTime.utc(2026, 11, 27, 12)),
      const Duration(hours: -5),
    );
    expect(
      offsetAt('America/Winnipeg', DateTime.utc(2027, 1, 15, 12)),
      const Duration(hours: -5),
    );
  });

  // rearguard 形式で生成されていること（main 形式だとアイルランドの冬時間が
  // 負のDSTとして isDst=true になる）
  test('Europe/Dublin は夏(IST)がDST、冬(GMT)が標準時', () {
    final dublin = tz.getLocation('Europe/Dublin');
    final summer = dublin.timeZone(
      DateTime.utc(2026, 7, 15).millisecondsSinceEpoch,
    );
    final winter = dublin.timeZone(
      DateTime.utc(2026, 1, 15).millisecondsSinceEpoch,
    );
    expect(summer.isDst, isTrue);
    expect(summer.abbreviation, 'IST');
    expect(winter.isDst, isFalse);
    expect(winter.abbreviation, 'GMT');
  });

  // tzdata 2026f: キューバは 2026-11-01 に -05 へ戻さず -04 を継続
  test('America/Havana は 2026年11月以降も -04', () {
    expect(
      offsetAt('America/Havana', DateTime.utc(2026, 11, 27, 12)),
      const Duration(hours: -4),
    );
  });

  // zic -b fat の遷移は 2037 年まで。packages/timezone の footer 展開で
  // 2038 年以降もサマータイムが続くこと
  group('2038年以降のサマータイム', () {
    test('America/New_York は 2040年夏が EDT、冬が EST', () {
      expect(
        offsetAt('America/New_York', DateTime.utc(2040, 7, 1)),
        const Duration(hours: -4),
      );
      expect(
        offsetAt('America/New_York', DateTime.utc(2040, 1, 15)),
        const Duration(hours: -5),
      );
      // 2040年は 3/11 と 11/4 に切り替え
      expect(
        offsetAt('America/New_York', DateTime.utc(2040, 3, 11, 6, 59)),
        const Duration(hours: -5),
      );
      expect(
        offsetAt('America/New_York', DateTime.utc(2040, 3, 11, 7)),
        const Duration(hours: -4),
      );
    });

    test('南半球 Australia/Sydney は 2050年1月が AEDT', () {
      expect(
        offsetAt('Australia/Sydney', DateTime.utc(2050, 1, 15)),
        const Duration(hours: 11),
      );
      expect(
        offsetAt('Australia/Sydney', DateTime.utc(2050, 7, 15)),
        const Duration(hours: 10),
      );
    });

    test('Europe/Dublin は 2045年夏が IST (DST)', () {
      final zone = tz
          .getLocation('Europe/Dublin')
          .timeZone(DateTime.utc(2045, 7, 15).millisecondsSinceEpoch);
      expect(zone.isDst, isTrue);
      expect(zone.abbreviation, 'IST');
    });

    test('2100年まで続く', () {
      expect(
        offsetAt('Europe/Berlin', DateTime.utc(2100, 7, 1)),
        const Duration(hours: 2),
      );
      expect(
        offsetAt('Asia/Tokyo', DateTime.utc(2100, 7, 1)),
        const Duration(hours: 9),
      );
    });
  });

  test('変換の道具が、最初の変更（地方平均時から標準時）を捨てない', () {
    const lmt = tz.TimeZone(
      Duration(hours: 9, minutes: 18, seconds: 59),
      isDst: false,
      abbreviation: 'LMT',
    );
    const jst = tz.TimeZone(
      Duration(hours: 9),
      isDst: false,
      abbreviation: 'JST',
    );
    final start = DateTime.utc(1887, 12, 31, 15).millisecondsSinceEpoch;
    final db = tz.LocationDatabase()
      ..add(tz.Location('Asia/Tokyo', [start], [1], [lmt, jst]));
    final location = filterTimeZoneData(db).db.get('Asia/Tokyo');

    expect(location.timeZone(start - 1).abbreviation, 'LMT');
    expect(location.lookupTimeZone(start).start, start);
    expect(location.timeZone(start).abbreviation, 'JST');
  });
}
