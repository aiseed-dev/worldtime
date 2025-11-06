import 'package:flutter/material.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:worldtime/screens/main_screen.dart';
import 'services/favorite_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'theme/app_theme.dart';
import 'services/database_helper.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

void main() async {
  // Flutter の初期化を確実に行う
  WidgetsFlutterBinding.ensureInitialized();

  // タイムゾーンデータベースの初期化
  tz.initializeTimeZones();
  // 地点データの読み込み（locations.jsonから全地点）
  // await LocationService.instance.initialize();
  await initializeDateFormatting('ja_JP', null);
  // お気に入りサービスの初期化（SharedPreferences読み込み）
  await FavoriteService.instance.initialize();
  DatabaseHelper.initializeFfi();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '世界時計',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // システム設定に従う
      navigatorObservers: [routeObserver],
      home: const MainScreen(),
    );
  }
}
