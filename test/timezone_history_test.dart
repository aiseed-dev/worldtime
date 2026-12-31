// tzdata の版と、変更の歴史（組み立て、説明、画面）を確かめる

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:worldtime/core/services/country_time_system_service.dart';
import 'package:worldtime/core/services/timezone_database.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/core/services/timezone_notes_service.dart';
import 'package:worldtime/core/services/timezone_shared_records.dart';
import 'package:worldtime/features/clock/screens/country_history_screen.dart';
import 'package:worldtime/features/clock/screens/timezone_history_screen.dart';
import 'package:worldtime/features/clock/widgets/dst_schedule_widget.dart';
import 'package:worldtime/features/location/screens/country_detail_screen.dart';
import 'package:worldtime/shared/utils/timezone_history.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('ja');
    await TimezoneDatabase.initialize();
  });

  // 夏時間のある地点とない地点では、カードの作りが違う
  for (final zone in ['America/New_York', 'Asia/Tokyo']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$zone のカードに版が出て、360px（文字 $scale 倍）に収まる', (tester) async {
        tester.view.physicalSize = const Size(360, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(360, 1600),
                textScaler: TextScaler.linear(scale),
              ),
              child: Scaffold(
                body: SingleChildScrollView(
                  child: DstScheduleWidget(timezone: zone),
                ),
              ),
            ),
          ),
        );

        expect(
          find.text('タイムゾーンデータ ${TimezoneDatabase.version}'),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('変更の歴史'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  final now = DateTime.utc(2026, 12, 31);

  test('東京: 1888年の標準時の開始と、1948〜1951年の夏時間', () {
    final items = getTimezoneHistory('Asia/Tokyo', now: now);
    final first = items.first as StandardTimeChange;
    expect(first.isFirstStandardTime, isTrue);
    expect(formatUtcOffset(first.before.offset), 'UTC+09:18:59');
    expect(wallClock(first.at, first.clockAfter), DateTime.utc(1888));

    final daylight = items.skip(1).cast<DaylightTimeSeries>().toList();
    expect(daylight.expand((s) => s.periods), hasLength(4));
    expect(daylight.any((s) => s.continues), isFalse);
  });

  test('ニューヨーク: 毎年の夏時間を1つにまとめ、今の決まりは続く', () {
    final items = getTimezoneHistory('America/New_York', now: now);
    expect(
      items.first.at,
      DateTime.utc(1883, 11, 18, 17).millisecondsSinceEpoch,
    );
    final last = items.last as DaylightTimeSeries;
    expect(wallClock(last.at, last.zone.offset).year, 2007);
    expect(last.continues, isTrue);
  });

  test('サモア: 日付変更線の移動で2011年12月30日が飛ぶ', () {
    final change = getTimezoneHistory(
      'Pacific/Apia',
      now: now,
    ).whereType<StandardTimeChange>().last;
    expect(
      wallClock(change.at, change.clockBefore),
      DateTime.utc(2011, 12, 30),
    );
    expect(wallClock(change.at, change.clockAfter), DateTime.utc(2011, 12, 31));
    expect(formatUtcOffset(change.after.offset), 'UTC+13');
  });

  test('全地点で、期間に抜けや重なりがなく、歴史を作れる', () {
    for (final zone in tz.timeZoneDatabase.locations.keys) {
      final periods = getTimezonePeriods(zone);
      expect(periods.first.start, isNull, reason: zone);
      expect(periods.last.end, isNull, reason: zone);
      for (var i = 1; i < periods.length; i++) {
        expect(periods[i].start, periods[i - 1].end, reason: zone);
      }
      final items = getTimezoneHistory(zone, now: now);
      for (var i = 1; i < items.length; i++) {
        expect(
          items[i].at,
          greaterThanOrEqualTo(items[i - 1].at),
          reason: zone,
        );
      }
    }
  });

  test('説明は、tzdata にある地点だけに付いている', () async {
    final json = jsonDecode(
      File(TimezoneNotesService.assetPath).readAsStringSync(),
    );
    for (final zone in (json['notes'] as Map<String, dynamic>).keys) {
      expect(
        jsonEncode(json['notes'][zone]),
        isNot(contains('tzdata')),
        reason: zone,
      );
      expect(tz.timeZoneDatabase.locations.keys, contains(zone));
      expect(await TimezoneNotesService.notesFor(zone), isNotEmpty);
    }
    expect(await TimezoneNotesService.notesFor('Etc/UTC'), isEmpty);
  });

  for (final width in [360.0, 1280.0]) {
    testWidgets('歴史の画面が幅 $width に収まり、夏時間の年ごとの日付を開ける', (tester) async {
      tester.view.physicalSize = Size(width, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: TimezoneHistoryScreen(timezone: 'Asia/Tokyo')),
      );
      await tester.pumpAndSettle();
      expect(find.text('夏時間は4年だけ'), findsOneWidget);
      expect(find.text('1888年　標準時の開始'), findsOneWidget);
      expect(
        find.text(
          '時計を18分59秒戻す\n'
          '1888-01-01 (日) 00:18:59\n→ 1888-01-01 (日) 00:00:00',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('1948年　夏時間'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1948-05-02 (日) 01:00:00'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('数字だけの略称は重ねて書かず、年をまたぐ夏時間は翌年と書く', (tester) async {
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: TimezoneHistoryScreen(timezone: 'Pacific/Apia')),
    );
    await tester.pumpAndSettle();
    expect(find.text('UTC-11 → UTC+13'), findsOneWidget);
    expect(find.textContaining('時計を24時間進める'), findsOneWidget);
    expect(find.text('9月〜翌年4月、1時間進める'), findsWidgets);
    expect(find.textContaining('+14 UTC+14'), findsNothing);
  });

  testWidgets('ほかの地点の記録を使う地点では、どこの記録かを示す', (tester) async {
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: TimezoneHistoryScreen(timezone: 'Europe/Stockholm'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('ベルリン（ドイツ）の記録です'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: TimezoneHistoryScreen(key: UniqueKey(), timezone: 'Asia/Tokyo'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('の記録です'), findsNothing);
  });

  test('記録が同じ地点は、必ずどちらかが「共通」の一覧にある', () {
    final shared =
        (jsonDecode(File(TimezoneSharedRecords.assetPath).readAsStringSync())
                as Map)
            .cast<String, String>();
    final owners = <String, String>{};
    for (final zone in _countryZones()) {
      if (shared.containsKey(zone)) continue;
      final record = getTimezonePeriods(zone)
          .map((p) => '${p.start} ${p.zone.offset} ${p.zone.abbreviation}')
          .join(',');
      expect(owners[record], isNull, reason: '$zone と ${owners[record]}');
      owners[record] = zone;
    }
  });

  test('国の制度の説明は、実在する国だけにあり、見出し・本文・出典がそろう', () async {
    final json =
        jsonDecode(File(CountryTimeSystemService.assetPath).readAsStringSync())
            as Map<String, dynamic>;
    final codes = _countries().map((c) => c['country_code']).toSet();
    for (final MapEntry(key: code, value: country)
        in (json['countries'] as Map<String, dynamic>).entries) {
      expect(codes, contains(code));
      expect(jsonEncode(country), isNot(contains('tzdata')), reason: code);
      for (final source in country['sources'] as List) {
        expect(source['url'], startsWith('http'), reason: code);
      }
      final system = await CountryTimeSystemService.systemOf(code);
      expect(system!.points, isNotEmpty, reason: code);
      expect(system.sources, isNotEmpty, reason: code);
    }
    expect(await CountryTimeSystemService.systemOf('JP'), isNull);
  });

  test('都市名に州名を添え、かっこは重ねない', () {
    expect(placeNameWithState('モンティチェロ', 'ケンタッキー州'), 'モンティチェロ（ケンタッキー州）');
    expect(placeNameWithState('ホノルル（ハワイ）', 'ハワイ州'), 'ホノルル（ハワイ州）');
    expect(placeNameWithState('バイーア（サルバドール）', 'バイーア州 '), 'バイーア（サルバドール、バイーア州）');
    expect(placeNameWithState('東京', ''), '東京');
    expect(placeNameWithState('東京', null), '東京');
  });

  test('日本語の州名の欄に、英語が入っていない', () {
    for (final file
        in Directory('assets/locations')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))) {
      final json = jsonDecode(file.readAsStringSync());
      if (json is! Map) continue;
      expect(
        json['state_name'] ?? '',
        isNot(contains(RegExp('[A-Za-z]'))),
        reason: file.path,
      );
    }
  });

  test('国の画面のまとまりは、今のタイムゾーンのデータと合っている', () {
    for (final country in _countries()) {
      for (final group in country['timezones'] as List) {
        final reason = '${country['country_code']} ${group['comment']}';
        final expected = (group['offset'] as List).cast<int>().toSet();
        for (final zone in group['timezones'] as List) {
          expect(
            getUpcomingOffsets(
              zone['name'] as String,
            ).map((o) => o.inMilliseconds).toSet(),
            expected,
            reason: '$reason ${zone['name']}',
          );
        }
        if ('${group['comment']}'.contains('夏時間なし')) {
          expect(expected, hasLength(1), reason: reason);
        }
      }
    }
  });

  for (final width in [360.0, 1280.0]) {
    testWidgets('国の歴史が幅 $width に収まり、制度を先に見せ、地点の歴史を開ける', (tester) async {
      tester.view.physicalSize = Size(width, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: CountryHistoryScreen(
            countryCode: 'US',
            countryName: 'アメリカ',
            groups: [
              (
                title: '東部時間',
                places: [(timezone: 'America/New_York', name: 'ニューヨーク')],
              ),
              (
                title: 'ハワイ時間',
                places: [(timezone: 'Pacific/Honolulu', name: 'ホノルル')],
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('制度の特徴')).dy,
        lessThan(tester.getTopLeft(find.text('地域ごとの歴史')).dy),
      );
      expect(find.text('時間帯の境界は国が決める'), findsOneWidget);
      expect(find.textContaining('鉄道が決めた標準時'), findsOneWidget);

      await tester.tap(find.text('ニューヨーク'));
      await tester.pumpAndSettle();
      expect(find.text('America/New_York'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (code, screen) in [
    ('JP', TimezoneHistoryScreen),
    ('US', CountryHistoryScreen),
  ]) {
    testWidgets('$code の国の画面から、変更の歴史を開ける', (tester) async {
      tester.view.physicalSize = const Size(400, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(home: CountryDetailScreen(countryCode: code)),
        );
        await Future<void>.delayed(const Duration(seconds: 1));
      });
      await tester.pump();
      await tester.tap(find.text('変更の歴史'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(screen), findsOneWidget);
      if (code == 'US') {
        await tester.scrollUntilVisible(
          find.text('モンティチェロ（ケンタッキー州）'),
          400,
          scrollable: find
              .descendant(
                of: find.byType(CountryHistoryScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
      }
    });
  }
}

/// 国の画面に出る、すべての地点
Iterable<String> _countryZones() sync* {
  for (final country in _countries()) {
    for (final group in country['timezones'] as List) {
      for (final zone in group['timezones'] as List) {
        yield zone['name'] as String;
      }
    }
  }
}

Iterable<Map<String, dynamic>> _countries() => Directory('assets/country')
    .listSync()
    .whereType<File>()
    .where((f) => f.path.endsWith('.json'))
    .map((f) => jsonDecode(f.readAsStringSync()))
    .whereType<Map<String, dynamic>>()
    .where((json) => json.containsKey('timezones'));
