// 都市の画面の「国/住所」「Address」から、国の画面を開けることの検証
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/location/screens/country_detail_screen.dart';
import 'package:worldtime/features/location/screens/location_detail_screen.dart';

FavoriteData _reykjavik({String? countryCode}) => FavoriteData(
  id: 'Atlantic/Reykjavik',
  name: 'レイキャビク',
  nameEn: 'Reykjavik',
  countryCode: countryCode,
  address: 'アイスランド',
  addressEn: 'Iceland',
  timezone: 'Atlantic/Reykjavik',
  latitude: 64.15,
  longitude: -21.95,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('ja');
    tz.initializeDatabase(
      File('assets/timezone/latest_all.tzf').readAsBytesSync(),
    );
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(
    WidgetTester tester,
    FavoriteData city, {
    double width = 360,
  }) async {
    tester.view.physicalSize = Size(width, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: LocationDetailScreen(location: city)),
    );
    await tester.pump();
  }

  for (final (width, label) in [
    (360.0, '国/住所'),
    (360.0, 'Address (English)'),
    (1280.0, '国/住所'),
  ]) {
    testWidgets('幅 $width で「$label」を押すと、国の画面が開く', (tester) async {
      await pump(tester, _reykjavik(countryCode: 'IS'), width: width);
      await tester.tap(find.text(label));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final screen = tester.widget<CountryDetailScreen>(
        find.byType(CountryDetailScreen),
      );
      expect(screen.countryCode, 'IS');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('国コードのない地点では、押しても何も起きない', (tester) async {
    await pump(tester, _reykjavik());
    await tester.tap(find.text('国/住所'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CountryDetailScreen), findsNothing);
  });
}
