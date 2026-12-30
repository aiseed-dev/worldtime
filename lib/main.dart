import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:worldtime/navigation/main_screen.dart';
import 'package:worldtime/core/theme/app_theme.dart';
import 'package:worldtime/core/services/database_helper.dart';
import 'package:worldtime/core/services/timezone_database.dart';
import 'package:worldtime/core/services/settings_service.dart';
import 'package:worldtime/core/services/deep_link_service.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/features/reminder/services/reminder_service.dart';
import 'package:worldtime/shared/services/tts_service.dart';
import 'package:worldtime/features/widget/services/home_widget_service.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  // Flutter の初期化を確実に行う
  WidgetsFlutterBinding.ensureInitialized();

  // 画面の向きを固定（必要に応じて）
  // Webでは screen.orientation.lock() が未対応のブラウザで
  // 完了しないことがあるためスキップする（Webに向き固定は不要）
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // タイムゾーンデータベースの初期化
  await TimezoneDatabase.initialize();
  // データベースファクトリを初期化（プラットフォーム別、Web含む）
  // 他のDBアクセスより先に実行する必要がある
  await DatabaseHelper.initializeFfi();
  await SettingsService.instance.initialize();
  await initializeDateFormatting('ja_JP', null);
  // お気に入りサービスの初期化（SharedPreferences読み込み）
  await FavoriteService.instance.initialize();
  try {
    await ReminderService.instance.initialize();
  } catch (e) {
    // 通知やDBの初期化失敗でアプリ全体を落とさない
    debugPrint('ReminderService initialization failed: $e');
  }
  // TTS サービスの初期化
  try {
    await TtsService.instance.initialize();
  } catch (e) {
    // TTSが使えない環境でもアプリ全体を落とさない
    debugPrint('TtsService initialization failed: $e');
  }
  
  // ディープリンクサービスの初期化
  DeepLinkService.instance.navigatorKey = navigatorKey;
  await DeepLinkService.instance.initialize();

  // ホーム画面ウィジェットサービスの初期化
  await HomeWidgetService.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final _settingsService = SettingsService.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // テーマ変更時にアプリ全体を再構築
    _settingsService.onThemeChanged = () {
      if (mounted) {
        setState(() {});
      }
    };
    // お気に入り変更時にウィジェットを更新
    FavoriteService.instance.onFavoritesChanged = () {
      HomeWidgetService.instance.updateWidget();
    };
    // Navigator構築後に、起動時に届いたディープリンクを処理
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkService.instance.processPendingLink();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settingsService.onThemeChanged = null;
    FavoriteService.instance.onFavoritesChanged = null;
    DeepLinkService.instance.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // アプリがバックグラウンドに行く時やフォアグラウンドに戻る時にウィジェットを更新
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.resumed) {
      HomeWidgetService.instance.updateWidget();
    }
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '世界時計',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      navigatorObservers: [routeObserver],

      // ローカライゼーション設定
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ja', 'JP'),
        Locale('en', 'US'),
      ],
      locale: const Locale('ja', 'JP'),

      // テーマ設定
      themeMode: _settingsService.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      // ホーム画面
      home: const MainScreen(),
    );
  }
}
