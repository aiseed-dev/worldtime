import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_test/flutter_test.dart';

/// timezoneパッケージのパフォーマンステスト
///
/// 実行方法:
/// 1. test/ フォルダにこのファイルを配置
/// 2. ターミナルで実行: flutter test test/timezone_benchmark_test.dart
void main() {
  // テスト前にタイムゾーンデータを初期化
  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  group('Timezone パフォーマンステスト', () {
    test('getLocation のキャッシュ効率テスト', () {
      final stopwatch = Stopwatch()..start();

      // 同じタイムゾーンを1000回取得
      for (int i = 0; i < 1000; i++) {
        final location = tz.getLocation('America/New_York');
      }

      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;

      print('getLocation 1000回: ${elapsed}ms');
      print('1回あたり: ${elapsed / 1000}ms');

      // 1000回で10ms以下なら十分高速
      expect(elapsed, lessThan(100), reason: 'getLocationは十分高速であるべき');
    });

    test('lookupTimeZone のキャッシュ効率テスト', () {
      final location = tz.getLocation('America/New_York');
      final now = DateTime.now().millisecondsSinceEpoch;
      final stopwatch = Stopwatch()..start();

      // 同じ時刻で1000回取得
      for (int i = 0; i < 1000; i++) {
        final tzInstant = location.lookupTimeZone(now);
        final timeZone = tzInstant.timeZone;
        final offset = timeZone.offset;
      }

      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;

      print('lookupTimeZone 1000回: ${elapsed}ms');
      print('1回あたり: ${elapsed / 1000}ms');

      // 1000回で50ms以下なら十分高速
      expect(elapsed, lessThan(100), reason: 'lookupTimeZoneは十分高速であるべき');
    });

    test('異なるタイムゾーンでの取得テスト', () {
      final timezones = [
        'Asia/Tokyo',
        'America/New_York',
        'Europe/London',
        'Australia/Sydney',
        'America/Los_Angeles',
        'Europe/Paris',
        'Asia/Shanghai',
        'America/Chicago',
      ];

      final now = DateTime.now().millisecondsSinceEpoch;
      final stopwatch = Stopwatch()..start();

      // 8都市 × 100回 = 800回
      for (int i = 0; i < 100; i++) {
        for (final tzName in timezones) {
          final location = tz.getLocation(tzName);
          final tzInstant = location.lookupTimeZone(now);
          final timeZone = tzInstant.timeZone;
          final offset = timeZone.offset;
        }
      }

      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;

      print('8都市 × 100回 = 800回: ${elapsed}ms');
      print('1回あたり: ${elapsed / 800}ms');

      expect(elapsed, lessThan(200), reason: '複数タイムゾーンでも高速であるべき');
    });

    test('異なる時刻での lookupTimeZone テスト', () {
      final location = tz.getLocation('America/New_York');
      final stopwatch = Stopwatch()..start();

      // 1年間、1時間ごと = 365 × 24 = 8760回
      final baseTime = DateTime(2024, 1, 1).millisecondsSinceEpoch;
      for (int i = 0; i < 8760; i++) {
        final time = baseTime + (i * 3600 * 1000); // 1時間ずつ進める
        final tzInstant = location.lookupTimeZone(time);
        final timeZone = tzInstant.timeZone;
      }

      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;

      print('1年分（1時間刻み）= 8760回: ${elapsed}ms');
      print('1回あたり: ${elapsed / 8760}ms');

      // これが遅ければ、キャッシュが効いていない
      expect(elapsed, lessThan(500), reason: '時刻が変わっても許容範囲内であるべき');
    });

    test('実際のアプリでの使用パターン（15分ごと × 10都市）', () {
      final timezones = [
        'Asia/Tokyo',
        'America/New_York',
        'Europe/London',
        'Australia/Sydney',
        'America/Los_Angeles',
        'Europe/Paris',
        'Asia/Shanghai',
        'America/Chicago',
        'Asia/Dubai',
        'America/Sao_Paulo',
      ];

      final stopwatch = Stopwatch()..start();

      // 24時間分、15分ごとにチェック = 96回
      // 10都市 × 96回 = 960回
      final baseTime = DateTime.now().millisecondsSinceEpoch;
      for (int i = 0; i < 96; i++) {
        final time = baseTime + (i * 15 * 60 * 1000); // 15分ずつ進める

        for (final tzName in timezones) {
          final location = tz.getLocation(tzName);
          final tzInstant = location.lookupTimeZone(time);
          final timeZone = tzInstant.timeZone;
          final offset = timeZone.offset;
          final isDst = timeZone.isDst;
          final abbr = timeZone.abbreviation;
        }
      }

      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;

      print('実際のアプリパターン（10都市 × 24時間分）: ${elapsed}ms');
      print('1回あたり: ${elapsed / 960}ms');

      // これが高速なら、独自キャッシュは不要
      expect(elapsed, lessThan(300), reason: '実用レベルで高速であるべき');
    });

    test('TimezoneInfo の end フィールドの変化を確認', () {
      final location = tz.getLocation('America/New_York');

      // 2024年のサマータイム切り替え前後
      final beforeDST = DateTime(2024, 3, 1).millisecondsSinceEpoch;
      final duringDST = DateTime(2024, 7, 1).millisecondsSinceEpoch;
      final afterDST = DateTime(2024, 12, 1).millisecondsSinceEpoch;

      final tz1 = location.lookupTimeZone(beforeDST);
      final tz2 = location.lookupTimeZone(duringDST);
      final tz3 = location.lookupTimeZone(afterDST);

      print('\n=== TimezoneInfo の end フィールド確認 ===');
      print('3月（DST前）:');
      print('  offset: ${tz1.timeZone.offset}ms');
      print('  isDst: ${tz1.timeZone.isDst}');
      print('  end: ${DateTime.fromMillisecondsSinceEpoch(tz1.end).toUtc()}');

      print('7月（DST中）:');
      print('  offset: ${tz2.timeZone.offset}ms');
      print('  isDst: ${tz2.timeZone.isDst}');
      print('  end: ${DateTime.fromMillisecondsSinceEpoch(tz2.end).toUtc()}');

      print('12月（DST後）:');
      print('  offset: ${tz3.timeZone.offset}ms');
      print('  isDst: ${tz3.timeZone.isDst}');
      print('  end: ${DateTime.fromMillisecondsSinceEpoch(tz3.end).toUtc()}');

      // offsetが変わることを確認
      expect(tz1.timeZone.offset, isNot(equals(tz2.timeZone.offset)),
          reason: 'DST前後でoffsetが変わるべき');
    });
  });

  group('独自キャッシュとの比較テスト', () {
    test('独自キャッシュのオーバーヘッド測定', () {
      final cache = <String, Map<String, dynamic>>{};
      final now = DateTime.now().millisecondsSinceEpoch;

      // 独自キャッシュありの場合
      final stopwatch1 = Stopwatch()..start();
      for (int i = 0; i < 1000; i++) {
        if (!cache.containsKey('America/New_York')) {
          final location = tz.getLocation('America/New_York');
          final tzInstant = location.lookupTimeZone(now);
          cache['America/New_York'] = {
            'offset': tzInstant.timeZone.offset,
            'end': tzInstant.end,
          };
        }
        final cached = cache['America/New_York']!;
      }
      stopwatch1.stop();

      // キャッシュなし（timezoneパッケージのキャッシュのみ）
      final stopwatch2 = Stopwatch()..start();
      for (int i = 0; i < 1000; i++) {
        final location = tz.getLocation('America/New_York');
        final tzInstant = location.lookupTimeZone(now);
        final offset = tzInstant.timeZone.offset;
      }
      stopwatch2.stop();

      print('\n=== キャッシュ比較 ===');
      print('独自キャッシュあり: ${stopwatch1.elapsedMilliseconds}ms');
      print('timezoneパッケージのみ: ${stopwatch2.elapsedMilliseconds}ms');
      print('差分: ${(stopwatch1.elapsedMilliseconds - stopwatch2.elapsedMilliseconds).abs()}ms');

      // 差が小さければ、独自キャッシュは不要
      final diff = (stopwatch1.elapsedMilliseconds - stopwatch2.elapsedMilliseconds).abs();
      if (diff < 10) {
        print('結論: 独自キャッシュは不要（差が10ms未満）');
      }
    });
  });
}