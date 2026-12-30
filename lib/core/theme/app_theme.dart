import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

class AppTheme {
  // カラーパレット
  //
  // 操作できるものは青 1 色、ほかは無彩色にする。空の色（SkyColors）は、
  // 都市の時刻を見せる所だけに使う。
  static const Color _blueLight = Color(0xFF0A66D0);
  static const Color _blueDark = Color(0xFF64B0FF);
  static const Color _bgLight = Color(0xFFF2F2F7);
  static const Color _bgDark = Colors.black;
  static const Color _cardLight = Colors.white;
  static const Color _cardDark = Color(0xFF1C1C1E);
  static const Color _fillLight = Color(0xFFE5E5EA);
  static const Color _fillDark = Color(0xFF2C2C2E);
  static const Color _lineLight = Color(0xFFD1D1D6);
  static const Color _lineDark = Color(0xFF38383A);
  static const Color _textLight = Color(0xFF1C1C1E);
  static const Color _textDark = Colors.white;
  static const Color _subtextLight = Color(0xFF636368);
  static const Color _subtextDark = Color(0xFFAEAEB2);

  // サマータイム一覧で、今の期間の行に付ける背景色
  static const Color currentRowLight = Color(0xFFE3EEFB);
  static const Color currentRowDark = Color(0xFF14304D);

  // 時差早見表専用の色
  // ラベル列（1列目）の背景色
  static const Color timeTableLabelBgLight = Color(0xFFF2F2F7);
  static const Color timeTableLabelBgDark = Color(0xFF2C2C2E);

  // ビジネス時間（isDaytime）の背景色
  static const Color timeTableDaytimeBgLight = Color(0xFFFFFFFF);
  static const Color timeTableDaytimeBgDark = Color(0xFF1C1C1E);

  // 深夜時間（isNighttime）の背景色（夜空の紺）
  static const Color timeTableNighttimeBgLight = Color(0xFFDCE2F3);
  static const Color timeTableNighttimeBgDark = Color(0xFF1B2658);

  // 罫線の色
  static const Color timeTableBorderLight = Color(0xFFD1D1D6);
  static const Color timeTableBorderDark = Color(0xFF38383A);

  // タイムゾーン遷移マーカーの色
  static const Color timeTableTransitionLight = Color(0xFFC25700); // オレンジ
  static const Color timeTableTransitionDark = Color(0xFFFBD38D); // 薄いオレンジ

  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  static InteractiveInkFeatureFactory? get _splashFactory =>
      _isIOS ? NoSplash.splashFactory : null;

  // ライトテーマ
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    colorScheme: ColorScheme.light(
      primary: _blueLight,
      secondary: _blueLight,
      surface: _cardLight,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: _textLight,
      onSurfaceVariant: _subtextLight,
      outline: _lineLight,
      outlineVariant: _lineLight,
      surfaceTint: Colors.transparent,
    ),

    appBarTheme: AppBarTheme(
      // iOS は中央、Android は左
      centerTitle: _isIOS,
      backgroundColor: _bgLight,
      foregroundColor: _textLight,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: _textLight,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    ),

    cardTheme: CardThemeData(
      color: _cardLight,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    listTileTheme: ListTileThemeData(
      tileColor: _cardLight,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _blueLight,
      foregroundColor: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: _fillLight,
      selectedColor: _blueLight,
      labelStyle: TextStyle(color: _textLight),
      secondaryLabelStyle: TextStyle(color: Colors.white),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),

    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: _textLight,
        letterSpacing: -0.8,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: _textLight,
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: _textLight,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: _textLight,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: _textLight, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, color: _subtextLight, height: 1.5),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: _subtextLight,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _lineLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _lineLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _blueLight, width: 2),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: _cardLight,
      indicatorColor: _fillLight,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: _blueLight);
        }
        return IconThemeData(color: _subtextLight);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _blueLight,
          );
        }
        return TextStyle(fontSize: 12, color: _subtextLight);
      }),
    ),

    dividerTheme: const DividerThemeData(color: _lineLight, thickness: 0.5),
    dividerColor: _lineLight,

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _blueLight,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    // iOS には波紋の表現がない
    splashFactory: _splashFactory,

    scaffoldBackgroundColor: _bgLight,
  );

  // ダークテーマ
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    colorScheme: ColorScheme.dark(
      primary: _blueDark,
      secondary: _blueDark,
      surface: _cardDark,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onSurface: _textDark,
      onSurfaceVariant: _subtextDark,
      outline: _lineDark,
      outlineVariant: _lineDark,
      surfaceTint: Colors.transparent,
    ),

    appBarTheme: AppBarTheme(
      // iOS は中央、Android は左
      centerTitle: _isIOS,
      backgroundColor: _bgDark,
      foregroundColor: _textDark,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: _textDark,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    ),

    cardTheme: CardThemeData(
      color: _cardDark,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    listTileTheme: ListTileThemeData(
      tileColor: _cardDark,
      textColor: _textDark,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _blueDark,
      foregroundColor: Colors.black,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: _cardDark,
      selectedColor: _blueDark,
      labelStyle: TextStyle(color: _textDark),
      secondaryLabelStyle: TextStyle(color: Colors.black),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),

    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: _textDark,
        letterSpacing: -0.8,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: _textDark,
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: _textDark,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: _textDark,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: _textDark, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, color: _subtextDark, height: 1.5),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: _subtextDark,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _cardDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _lineDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _lineDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _blueDark, width: 2),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: _cardDark,
      indicatorColor: _fillDark,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: _blueDark);
        }
        return IconThemeData(color: _subtextDark);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _blueDark,
          );
        }
        return TextStyle(fontSize: 12, color: _subtextDark);
      }),
    ),

    dividerTheme: const DividerThemeData(color: _lineDark, thickness: 0.5),
    dividerColor: _lineDark,

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _blueDark,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    // iOS には波紋の表現がない
    splashFactory: _splashFactory,

    scaffoldBackgroundColor: _bgDark,
  );
}
