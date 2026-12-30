// ホーム画面ウィジェットに渡すデータの形式テスト
//
// iOS（WorldClockWidget.swift の CityEntity）は4キーすべてが揃っていないと
// デコードに失敗し、Android（WorldClockWidgetProvider.kt）も同じキー名を読む。

import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/widget/services/home_widget_service.dart';

void main() {
  FavoriteData favorite({String? countryCode}) => FavoriteData(
        id: 'Asia/Tokyo',
        name: '東京',
        countryCode: countryCode,
        timezone: 'Asia/Tokyo',
        latitude: 0,
        longitude: 0,
      );

  test('id・名前・タイムゾーン・国旗を含む', () {
    expect(
      HomeWidgetService.instance.buildCityData(
        favorite: favorite(countryCode: 'jp'),
      ),
      {
        'id': 'Asia/Tokyo',
        'name': '東京',
        'timezone': 'Asia/Tokyo',
        'flag': '🇯🇵',
      },
    );
  });

  test('国コードがない場合も国旗キーは空文字で残る', () {
    expect(
      HomeWidgetService.instance.buildCityData(favorite: favorite())['flag'],
      '',
    );
  });
}
