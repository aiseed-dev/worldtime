import 'package:flutter/material.dart';

class AppTheme {
  // カラーパレット
  static const Color _primaryGray = Color(0xFF2D3748);
  static const Color _accentColor = Color(0xFF4A5568);
  static const Color _lightBg = Color(0xFFF7FAFC);
  static const Color _darkBg = Color(0xFF1A202C);
  static const Color _cardLight = Colors.white;
  static const Color _cardDark = Color(0xFF2D3748);
  static const Color _surfaceLight = Color(0xFFEDF2F7);
  static const Color _surfaceDark = Color(0xFF171923);

  // 詳細画面専用の色（他では使わない）
  static const Color detailScreenLightBg = Color(0xFFE8E3F5);
  static const Color detailScreenDarkBg = Color(0xFF2C2540);

  // 時差早見表専用の色
  // ラベル列（1列目）の背景色
  static const Color timeTableLabelBgLight = Color(0xFFEDF2F7);
  static const Color timeTableLabelBgDark = Color(0xFF171923);

  // ビジネス時間（isDaytime）の背景色
  static const Color timeTableDaytimeBgLight = Color(0xFFE6FFFA);  // 薄い青緑
  static const Color timeTableDaytimeBgDark = Color(0xFF234E52);   // 暗い青緑

  // 深夜時間（isNighttime）の背景色
  static const Color timeTableNighttimeBgLight = Color(0xFFE9D8FD);  // 薄い紫
  static const Color timeTableNighttimeBgDark = Color(0xFF44337A);   // 暗い紫

  // 罫線の色
  static const Color timeTableBorderLight = Color(0xFFE2E8F0);
  static const Color timeTableBorderDark = Color(0xFF4A5568);

  // タイムゾーン遷移マーカーの色
  static const Color timeTableTransitionLight = Color(0xFFED8936);  // オレンジ
  static const Color timeTableTransitionDark = Color(0xFFFBD38D);   // 薄いオレンジ

  // ライトテーマ
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    colorScheme: ColorScheme.light(
      primary: _primaryGray,
      secondary: _accentColor,
      surface: _surfaceLight,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFF1A202C),
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF1A202C),
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: Color(0xFF1A202C),
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    ),

    cardTheme: CardThemeData(
      color: _cardLight,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
    ),

    listTileTheme: ListTileThemeData(
      tileColor: _cardLight,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _primaryGray,
      foregroundColor: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: Color(0xFFEDF2F7),
      selectedColor: _primaryGray,
      labelStyle: TextStyle(color: Color(0xFF1A202C)),
      secondaryLabelStyle: TextStyle(color: Colors.white),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
    ),

    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1A202C),
        letterSpacing: -0.8,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A202C),
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A202C),
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: Color(0xFF1A202C),
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: Color(0xFF2D3748),
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: Color(0xFF718096),
        height: 1.5,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xFF718096),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _primaryGray, width: 2),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFE2E8F0),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: _primaryGray);
        }
        return IconThemeData(color: Color(0xFF718096));
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _primaryGray);
        }
        return TextStyle(fontSize: 12, color: Color(0xFF718096));
      }),
    ),

    scaffoldBackgroundColor: _lightBg,
  );

  // ダークテーマ
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    colorScheme: ColorScheme.dark(
      primary: Color(0xFF90CDF4),
      secondary: Color(0xFF63B3ED),
      surface: _surfaceDark,
      onPrimary: Color(0xFF1A202C),
      onSecondary: Color(0xFF1A202C),
      onSurface: Color(0xFFF7FAFC),
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xFF171923),
      foregroundColor: Color(0xFFF7FAFC),
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: Color(0xFFF7FAFC),
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    ),

    cardTheme: CardThemeData(
      color: _cardDark,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Color(0xFF4A5568), width: 1),
      ),
    ),

    listTileTheme: ListTileThemeData(
      tileColor: _cardDark,
      textColor: Color(0xFFF7FAFC),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF90CDF4),
      foregroundColor: Color(0xFF1A202C),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: _cardDark,
      selectedColor: Color(0xFF90CDF4),
      labelStyle: TextStyle(color: Color(0xFFF7FAFC)),
      secondaryLabelStyle: TextStyle(color: Color(0xFF1A202C)),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
    ),

    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Color(0xFFF7FAFC),
        letterSpacing: -0.8,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: Color(0xFFF7FAFC),
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: Color(0xFFF7FAFC),
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: Color(0xFFF7FAFC),
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: Color(0xFFE2E8F0),
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: Color(0xFFA0AEC0),
        height: 1.5,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xFFA0AEC0),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _cardDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Color(0xFF4A5568)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Color(0xFF4A5568)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Color(0xFF90CDF4), width: 2),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Color(0xFF171923),
      indicatorColor: Color(0xFF2D3748),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: Color(0xFF90CDF4));
        }
        return IconThemeData(color: Color(0xFFA0AEC0));
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF90CDF4));
        }
        return TextStyle(fontSize: 12, color: Color(0xFFA0AEC0));
      }),
    ),

    scaffoldBackgroundColor: _darkBg,
  );
}