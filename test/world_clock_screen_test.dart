import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:worldtime/core/theme/app_theme.dart';
import 'package:worldtime/features/clock/screens/world_clock_screen.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/main.dart';
import 'package:worldtime/shared/widgets/adaptive_controls.dart';

FavoriteData _city(String id, String name, double lat, double lon) =>
    FavoriteData(
      id: id,
      name: name,
      timezone: id,
      latitude: lat,
      longitude: lon,
    );

void main() {
  setUpAll(() async {
    tz_data.initializeTimeZones();
    await initializeDateFormatting('ja_JP', null);
    final cities = [
      _city('Asia/Tokyo', '東京', 35.68, 139.69),
      _city('America/New_York', 'ニューヨーク', 40.71, -74.01),
      _city('Europe/London', 'ロンドン', 51.51, -0.13),
      _city('Asia/Novosibirsk', 'サンクトペテルブルク', 59.94, 30.31),
    ];
    SharedPreferences.setMockInitialValues({
      'favorites': jsonEncode({for (final c in cities) c.id: c.toJson()}),
      'favorite_ids': [for (final c in cities) c.id],
    });
    await FavoriteService.instance.initialize();
  });

  Future<void> pumpAt(WidgetTester tester, Size size, ThemeData theme) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        navigatorObservers: [routeObserver],
        home: const WorldClockScreen(),
      ),
    );
    await tester.pump();
  }

  testWidgets('どの幅でもはみ出さず、都市を追加するボタンがある', (tester) async {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      for (final size in const [
        Size(360, 800),
        Size(430, 932),
        Size(768, 1024),
        Size(1280, 800),
      ]) {
        for (final base in [AppTheme.lightTheme, AppTheme.darkTheme]) {
          await pumpAt(tester, size, base.copyWith(platform: platform));
          // はみ出しは例外になる
          expect(tester.takeException(), isNull, reason: '$platform $size');
          expect(find.text('東京'), findsOneWidget);
          expect(find.byTooltip('都市を追加'), findsOneWidget);
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('カードは昼夜を言葉でも伝える', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpAt(tester, const Size(430, 932), AppTheme.lightTheme);
    expect(
      find.bySemanticsLabel(RegExp(r'^(夜|明け方|昼|夕方)\n[\s\S]*東京')),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    handle.dispose();
  });

  testWidgets('iPhone では iOS の部品で選び、選んだ値が返る', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: Builder(
          builder: (c) {
            context = c;
            return const Scaffold();
          },
        ),
      ),
    );

    final confirmed = showConfirmDialog(
      context,
      title: '削除確認',
      message: '削除しますか？',
      confirmLabel: '削除',
      destructive: true,
    );
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoAlertDialog), findsOneWidget);
    await tester.tap(find.text('削除'));
    await tester.pumpAndSettle();
    expect(await confirmed, isTrue);

    final choice = showChoices<int>(
      context,
      choices: const [Choice(-1, 'なし'), Choice(5, '5分前')],
      selected: -1,
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(CupertinoIcons.check_mark), findsOneWidget);
    await tester.tap(find.text('5分前'));
    await tester.pumpAndSettle();
    expect(await choice, 5);

    // 動かさずに完了を押すと、渡した日時がそのまま返る
    final date = pickDate(
      context,
      initial: DateTime.utc(2026, 3, 8, 2, 30),
      withTime: true,
    );
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsNWidgets(2));
    await tester.tap(find.text('完了'));
    await tester.pumpAndSettle();
    expect(await date, DateTime.utc(2026, 3, 8, 2, 30));
  });
}
