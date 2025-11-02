import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/location_data.dart';
import 'dart:convert';
import '../models/searched_location.dart';

/// 地点データを管理するサービス（シングルトン）
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  /// キャッシュ: id -> LocationData
  final Map<String, LocationData> _cache = {};

  /// 地点データを取得（キャッシュ優先）
  Future<LocationData> getLocationData(String id) async {
    // キャッシュにあればそれを返す
    if (_cache.containsKey(id)) {
      return _cache[id]!;
    }

    // キャッシュになければファイルから読み込み
    final location = await _loadLocationFromFile(id);

    // キャッシュに保存
    _cache[id] = location;

    return location;
  }

  /// ファイルから地点データを読み込む
  Future<LocationData> _loadLocationFromFile(String id) async {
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

  Future<List<SearchedLocation>> getSearchableLocations() async {
    try {
      final jsonString = await rootBundle.loadString('assets/locations/search.json');
      final List<dynamic> jsonList = json.decode(jsonString);

      return jsonList
          .map((json) => SearchedLocation.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('検索用地点リストの読み込みに失敗しました: $e');
    }
  }

  /// キャッシュをクリア
  void clearCache() {
    _cache.clear();
  }

  /// 特定の地点をキャッシュから削除
  void removeCacheById(String id) {
    _cache.remove(id);
  }

  /// キャッシュされている地点数を取得
  int get cacheSize => _cache.length;
}