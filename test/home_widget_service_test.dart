// ホーム画面ウィジェットに渡すデータの形式テスト
//
// iOS（WorldClockWidget.swift の CityEntity）は id・name・timezone・flag が
// 揃っていないとデコードに失敗し、Android（WorldClockWidgetProvider.kt）も
// 同じキー名を読む。

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/widget/services/home_widget_service.dart';

void main() {
  setUpAll(tz.initializeTimeZones);

  final nowMillis = DateTime.utc(2026, 1, 1).millisecondsSinceEpoch;

  Map<String, Object> build({
    String timezone = 'Asia/Tokyo',
    String? countryCode,
  }) => HomeWidgetService.instance.buildCityData(
    favorite: FavoriteData(
      id: 'city-id',
      name: '都市',
      countryCode: countryCode,
      timezone: timezone,
      latitude: 0,
      longitude: 0,
    ),
    nowMillis: nowMillis,
  );

  test('id・名前・タイムゾーン・国旗を含む', () {
    final data = build(countryCode: 'jp');
    expect(data['id'], 'city-id');
    expect(data['name'], '都市');
    expect(data['timezone'], 'Asia/Tokyo');
    expect(data['flag'], '🇯🇵');
    // 空の色の計算に使う
    expect(data['latitude'], isA<double>());
    expect(data['longitude'], isA<double>());
  });

  test('国コードがない場合も国旗キーは空文字で残る', () {
    expect(build()['flag'], '');
  });

  test('サマータイムの切り替えを含むオフセット表を渡す', () {
    final data = build(timezone: 'America/New_York');
    final offsets = data['offsets']! as List<List<int>>;
    // 2026-03-08 02:00 EST に夏時間へ切り替わる
    expect(offsets[0][1], -5 * 3600);
    expect(offsets[1], [
      DateTime.utc(2026, 3, 8, 7).millisecondsSinceEpoch,
      -4 * 3600,
    ]);
    expect(data['offsetsUntil'], greaterThan(nowMillis));
  });

  test('未知のタイムゾーンは表なしで渡す', () {
    final data = build(timezone: 'No/Where');
    expect(data.containsKey('offsets'), isFalse);
    expect(data['id'], 'city-id');
  });
}
