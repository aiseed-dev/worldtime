// lib/features/widget/services/home_widget_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';

/// ホーム画面ウィジェット管理サービス
class HomeWidgetService {
  static final HomeWidgetService instance = HomeWidgetService._internal();

  HomeWidgetService._internal();

  factory HomeWidgetService() => instance;

  // Android Widget Provider名
  static const String _androidWidgetName = 'WorldClockWidgetProvider';

  // iOSのApp Group ID（ios/WorldClockWidget と共有）
  static const String _iOSAppGroupId = 'group.net.timej.worldtime';

  // iOS Widgetのkind名（WorldClockWidget.swift の widgetKind と一致させる）
  static const String _iOSWidgetName = 'WorldClockWidget';

  // home_widgetがサポートするのはAndroid/iOSのみ
  bool _isSupported = true;

  /// 初期化
  Future<void> initialize() async {
    // Android/iOS以外はhome_widget未サポート
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      debugPrint('HomeWidget: ${kIsWeb ? 'web' : Platform.operatingSystem} is not supported');
      _isSupported = false;
      return;
    }

    try {
      // home_widgetの初期化
      await HomeWidget.setAppGroupId(_iOSAppGroupId);

      // 初回更新
      await updateWidget();
    } catch (e) {
      debugPrint('Error initializing HomeWidget: $e');
      _isSupported = false;
    }
  }

  /// ウィジェットを更新（タイムゾーン情報を保存）
  Future<void> updateWidget() async {
    if (!_isSupported) return;

    try {
      final favoriteService = FavoriteService.instance;
      final favorites = favoriteService.favorites;

      if (favorites.isEmpty) {
        await _clearWidgetData();
        return;
      }

      // 全てのお気に入り都市のタイムゾーン情報を作成（ウィジェット設定画面で選択肢として使用）
      final cities = <Map<String, String>>[];

      for (var i = 0; i < favorites.length; i++) {
        final favorite = favorites[i];
        final cityData = buildCityData(favorite: favorite);
        cities.add(cityData);
      }

      // JSONとして保存
      final citiesJson = jsonEncode(cities);
      await HomeWidget.saveWidgetData<String>('widget_cities', citiesJson);

      // ウィジェットを更新
      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
        iOSName: _iOSWidgetName,
      );

      debugPrint('Widget updated with ${cities.length} cities');
    } catch (e) {
      debugPrint('Error updating widget: $e');
    }
  }

  /// 都市データを構築（タイムゾーン情報のみ）
  @visibleForTesting
  Map<String, String> buildCityData({
    required FavoriteData favorite,
  }) {
    // 国旗絵文字を取得
    final flag = _countryCodeToEmoji(favorite.countryCode ?? '');

    return {
      'id': favorite.id, // iOSウィジェットの都市選択で使用
      'name': favorite.name,
      'timezone': favorite.timezone,
      'flag': flag,
    };
  }

  /// 国コードを国旗絵文字に変換
  String _countryCodeToEmoji(String countryCode) {
    if (countryCode.isEmpty || countryCode.length != 2) {
      return '';
    }

    final upperCode = countryCode.toUpperCase();
    final first = upperCode.codeUnitAt(0) - 0x41 + 0x1F1E6;
    final second = upperCode.codeUnitAt(1) - 0x41 + 0x1F1E6;

    return String.fromCharCodes([first, second]);
  }

  /// ウィジェットデータをクリア
  Future<void> _clearWidgetData() async {
    if (!_isSupported) return;

    await HomeWidget.saveWidgetData<String>('widget_cities', '[]');
    await HomeWidget.updateWidget(
      androidName: _androidWidgetName,
      iOSName: _iOSWidgetName,
    );
  }
}
