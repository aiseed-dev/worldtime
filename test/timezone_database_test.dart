// assets/timezone/latest_all.tzf（scripts/update_tzdata.sh で生成）の検証

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
    expect(offsetAt('Asia/Tokyo', DateTime.utc(2026, 1, 1)),
        const Duration(hours: 9));
  });

  // tzdata 2026e: マニトバ州は 2026-11-01 から通年 -05 (EST)
  test('America/Winnipeg は 2026年11月以降も -05', () {
    expect(offsetAt('America/Winnipeg', DateTime.utc(2026, 11, 27, 12)),
        const Duration(hours: -5));
    expect(offsetAt('America/Winnipeg', DateTime.utc(2027, 1, 15, 12)),
        const Duration(hours: -5));
  });

  // rearguard 形式で生成されていること（main 形式だとアイルランドの冬時間が
  // 負のDSTとして isDst=true になる）
  test('Europe/Dublin は夏(IST)がDST、冬(GMT)が標準時', () {
    final dublin = tz.getLocation('Europe/Dublin');
    final summer = dublin.timeZone(DateTime.utc(2026, 7, 15).millisecondsSinceEpoch);
    final winter = dublin.timeZone(DateTime.utc(2026, 1, 15).millisecondsSinceEpoch);
    expect(summer.isDst, isTrue);
    expect(summer.abbreviation, 'IST');
    expect(winter.isDst, isFalse);
    expect(winter.abbreviation, 'GMT');
  });

  // tzdata 2026f: キューバは 2026-11-01 に -05 へ戻さず -04 を継続
  test('America/Havana は 2026年11月以降も -04', () {
    expect(offsetAt('America/Havana', DateTime.utc(2026, 11, 27, 12)),
        const Duration(hours: -4));
  });
}
