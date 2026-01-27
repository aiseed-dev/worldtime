// lib/features/widget/services/home_widget_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';

/// ホーム画面ウィジェット管理サービス
class HomeWidgetService {
  static final HomeWidgetService instance = HomeWidgetService._internal();

  HomeWidgetService._internal();

  factory HomeWidgetService() => instance;

  // Android Widget Provider名
  static const String _androidWidgetName = 'WorldClockWidgetProvider';

  // iOSグループID（将来用）
  static const String _iOSAppGroupId = 'group.net.timej.worldtime';

  /// 初期化
  Future<void> initialize() async {
    // home_widgetの初期化
    await HomeWidget.setAppGroupId(_iOSAppGroupId);

    // 初回更新
    await updateWidget();
  }

  /// ウィジェットを更新
  Future<void> updateWidget() async {
    try {
      final favoriteService = FavoriteService.instance;
      final favorites = favoriteService.favorites;

      if (favorites.isEmpty) {
        await _clearWidgetData();
        return;
      }

      // 基準地点（最初のお気に入り）
      final referenceLocation = favorites.first;
      final referenceTimezone = tz.getLocation(referenceLocation.timezone);
      final now = DateTime.now();
      final referenceNow = tz.TZDateTime.from(now, referenceTimezone);

      // 最大3都市分のデータを作成
      final cities = <Map<String, String>>[];
      final displayCount = favorites.length.clamp(0, 3);

      for (var i = 0; i < displayCount; i++) {
        final favorite = favorites[i];
        final cityData = _buildCityData(
          favorite: favorite,
          now: now,
          referenceNow: referenceNow,
        );
        cities.add(cityData);
      }

      // JSONとして保存
      final citiesJson = jsonEncode(cities);
      await HomeWidget.saveWidgetData<String>('widget_cities', citiesJson);

      // ウィジェットを更新
      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
        iOSName: 'WorldClockWidget', // 将来のiOS用
      );

      debugPrint('Widget updated with ${cities.length} cities');
    } catch (e) {
      debugPrint('Error updating widget: $e');
    }
  }

  /// 都市データを構築
  Map<String, String> _buildCityData({
    required FavoriteData favorite,
    required DateTime now,
    required tz.TZDateTime referenceNow,
  }) {
    final timezone = tz.getLocation(favorite.timezone);
    final localTime = tz.TZDateTime.from(now, timezone);

    // 時刻フォーマット
    final timeFormat = DateFormat('HH:mm');
    final timeStr = timeFormat.format(localTime);

    // 時差計算
    final diffMinutes = localTime.timeZoneOffset.inMinutes -
                        referenceNow.timeZoneOffset.inMinutes;
    final diffHours = diffMinutes / 60;
    String diffStr = '';
    if (diffHours > 0) {
      diffStr = '+${diffHours.toStringAsFixed(diffHours.truncateToDouble() == diffHours ? 0 : 1)}';
    } else if (diffHours < 0) {
      diffStr = diffHours.toStringAsFixed(diffHours.truncateToDouble() == diffHours ? 0 : 1);
    }

    // 国旗絵文字を取得
    final flag = _countryCodeToEmoji(favorite.countryCode ?? '');

    return {
      'name': favorite.name,
      'time': timeStr,
      'diff': diffStr,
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
    await HomeWidget.saveWidgetData<String>('widget_cities', '[]');
    await HomeWidget.updateWidget(
      androidName: _androidWidgetName,
      iOSName: 'WorldClockWidget',
    );
  }
}
