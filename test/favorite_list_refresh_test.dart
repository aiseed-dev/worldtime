// 別のタブでお気に入りを変えたとき、世界時計の一覧がその場で変わること
//
// タブは IndexedStack で残るため、切り替えるだけでは一覧が組み直されない。

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/features/favorites/widgets/favorite_clock_list_widget.dart';
import 'package:worldtime/main.dart';

FavoriteData _favorite(String id, String name) =>
    FavoriteData(id: id, name: name, timezone: id, latitude: 0, longitude: 0);

void main() {
  testWidgets('追加と削除が、画面を移らなくても一覧に出る', (tester) async {
    tz_data.initializeTimeZones();
    final tokyo = _favorite('Asia/Tokyo', '東京');
    SharedPreferences.setMockInitialValues({
      'favorites': jsonEncode({tokyo.id: tokyo.toJson()}),
      'favorite_ids': [tokyo.id],
    });
    await FavoriteService.instance.initialize();

    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [routeObserver],
        home: const Scaffold(body: FavoriteClockListWidget()),
      ),
    );
    expect(find.text('東京'), findsOneWidget);
    expect(find.text('カラチ'), findsNothing);

    FavoriteService.instance.addToFavorites(_favorite('Asia/Karachi', 'カラチ'));
    await tester.pump();
    expect(find.text('カラチ'), findsOneWidget);

    FavoriteService.instance.deleteFavorite('Asia/Karachi');
    await tester.pump();
    expect(find.text('カラチ'), findsNothing);

    await tester.pumpWidget(const SizedBox());
  });
}
