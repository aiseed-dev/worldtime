// アプリ全体のスモークテスト
//
// MyApp を起動してメイン画面が構築できることを確認する。
// テスト環境ではプラットフォームチャネルが使えないため、
// sqflite は FFI 実装、SharedPreferences はモックを使用する。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

import 'package:worldtime/main.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    tz_data.initializeTimeZones();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('アプリ起動スモークテスト', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    // アプリのルートが構築されていること
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
