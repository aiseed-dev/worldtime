import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:worldtime/features/location/models/location_data.dart';
import 'package:worldtime/features/location/models/searched_location.dart';
import 'search_database_helper.dart';

/// 地点データを管理するサービス（シングルトン）
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  /// 地点データを取得
  Future<LocationData> getLocationData(String id) async {
    try {
      // assets/locations/Asia/Tokyo.json のようなパスを生成
      final path = 'assets/locations/$id.json';

      // JSONファイルを読み込み
      final jsonString = await rootBundle.loadString(path);

      // JSONをパース
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;

      // LocationDataに変換
      return LocationData.fromJson(jsonData);
    } catch (e) {
      throw Exception('地点データの読み込みに失敗しました: $id\nエラー: $e');
    }
  }

  /// 検索可能な地点リストを取得（SQLiteから）
  Future<List<SearchedLocation>> getSearchableLocations() async {
    try {
      return await SearchDatabaseHelper.instance.getAllLocations();
    } catch (e) {
      throw Exception('検索用地点リストの読み込みに失敗しました: $e');
    }
  }
}
