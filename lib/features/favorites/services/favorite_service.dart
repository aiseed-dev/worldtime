// lib/services/favorite_service.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/location/services/location_service.dart';

/// お気に入り管理サービス（メモリベース、同期処理）
///
/// 追加・削除・並べ替えのたびにリスナーへ通知する。
class FavoriteService extends ChangeNotifier {
  // シングルトンパターン
  static final FavoriteService instance = FavoriteService._internal();

  FavoriteService._internal();

  factory FavoriteService() => instance;

  static const String _favoritesKey = 'favorites';
  static const String _favoriteIdsKey = 'favorite_ids';

  // デフォルトのお気に入りID
  static const List<String> _defaultFavoriteIds = [
    'Asia/Tokyo',
    'America/Los_Angeles',
    'America/New_York',
  ];

  // メモリ上のデータ
  final Map<String, FavoriteData> _favorites = {};
  final List<String> _favoriteIds = [];
  bool _isInitialized = false;

  /// 初期化（アプリ起動時に一度だけ呼ぶ）
  Future<void> initialize() async {
    if (_isInitialized) return;

    final prefs = await SharedPreferences.getInstance();

    // お気に入りを読み込み
    final favoritesJson = prefs.getString(_favoritesKey);
    bool hasData = false;
    if (favoritesJson != null) {
      try {
        final Map<String, dynamic> map = jsonDecode(favoritesJson);
        _favorites.clear();
        map.forEach((key, value) {
          _favorites[key] = FavoriteData.fromJson(value);
        });
        hasData = _favorites.isNotEmpty;
      } catch (e) {
        debugPrint('Error loading favorites: $e');
      }
    }

    // お気に入りの順序を読み込み
    final favoriteIds = prefs.getStringList(_favoriteIdsKey) ?? [];
    _favoriteIds.clear();
    _favoriteIds.addAll(favoriteIds);

    // データがない場合はデフォルトを設定
    if (!hasData || _favorites.isEmpty) {
      await _setDefaultFavorites();
    } else {
      await _backfillElevation();
    }

    _isInitialized = true;
  }

  /// 標高データ導入前に保存されたお気に入りへ、地点データの標高を補完する
  Future<void> _backfillElevation() async {
    final locationService = LocationService.instance;
    var changed = false;

    for (final entry in _favorites.entries.toList()) {
      final favorite = entry.value;
      // assets/locations/ 由来の地点のみ（geonames: / manual: などは対象外）
      if (favorite.elevation != null || favorite.id.contains(':')) continue;
      try {
        final locationData = await locationService.getLocationData(favorite.id);
        if (locationData.elevation == null) continue;
        _favorites[entry.key] = favorite.withElevation(locationData.elevation);
        changed = true;
      } catch (e) {
        debugPrint('Error backfilling elevation for ${favorite.id}: $e');
      }
    }

    if (changed) {
      await _save();
      // 起動時の補完は「ユーザーの変更」ではないのでフラグを戻す
      _hasChanges = false;
    }
  }

  /// デフォルトのお気に入りを設定
  Future<void> _setDefaultFavorites() async {
    final locationService = LocationService.instance;

    for (final locationId in _defaultFavoriteIds) {
      try {
        final locationData = await locationService.getLocationData(locationId);
        final favoriteData = FavoriteData.fromLocationDataObject(locationData);

        _favorites[favoriteData.id] = favoriteData;
        if (!_favoriteIds.contains(favoriteData.id)) {
          _favoriteIds.add(favoriteData.id);
        }
      } catch (e) {
        debugPrint('Error loading default favorite $locationId: $e');
      }
    }
    await _save();
    // 初期設定の保存は「ユーザーの変更」ではないのでフラグを戻す
    _hasChanges = false;
  }

  // 変更フラグ
  bool _hasChanges = false;

  // お気に入り変更時のコールバック
  void Function()? onFavoritesChanged;

  /// 変更があったかチェック（リセットしない）
  bool hasChanges() {
    return _hasChanges;
  }

  /// フラグをリセット
  void resetChanges() {
    _hasChanges = false;
  }

  /// SharedPreferencesに保存
  Future<void> _save() async {
    _hasChanges = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();

      // お気に入りを保存
      final map = _favorites.map((key, value) => MapEntry(key, value.toJson()));
      await prefs.setString(_favoritesKey, jsonEncode(map));

      // 順序を保存
      await prefs.setStringList(_favoriteIdsKey, List.of(_favoriteIds));
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }

    // コールバックを呼び出し
    onFavoritesChanged?.call();
  }

  List<String> get favoriteIds => List.unmodifiable(_favoriteIds);

  /// お気に入り一覧（ユーザーが設定した順序）
  List<FavoriteData> get favorites {
    return _favoriteIds
        .where((id) => _favorites.containsKey(id))
        .map((id) => _favorites[id]!)
        .toList();
  }

  /// 特定のお気に入りを取得
  FavoriteData? getFavorite(String favoriteId) {
    return _favorites[favoriteId];
  }

  /// お気に入りに追加
  void addToFavorites(FavoriteData favorite) {
    _favorites[favorite.id] = favorite;

    if (!_favoriteIds.contains(favorite.id)) {
      _favoriteIds.add(favorite.id);
    }

    _save();
  }

  /// お気に入りを削除
  bool deleteFavorite(String favoriteId) {
    // 基準地点（最初のお気に入り）は削除できない
    if (_favoriteIds.isNotEmpty && _favoriteIds[0] == favoriteId) {
      return false; // 削除失敗
    }

    _favorites.remove(favoriteId);
    _favoriteIds.remove(favoriteId);
    _save();
    return true; // 削除成功
  }

  /// 基準地点かどうかチェック
  bool isBaseFavorite(String favoriteId) {
    return _favoriteIds.isNotEmpty && _favoriteIds[0] == favoriteId;
  }

  /// 表示順序を更新
  void reorderFavorites(List<String> orderedIds) {
    // 引数が内部リスト自身（またはそのビュー）でも安全なようにコピーしてから入れ替える
    final newOrder = List.of(orderedIds);
    _favoriteIds.clear();
    _favoriteIds.addAll(newOrder);
    _save();
  }

  /// 特定のお気に入りが存在するか
  bool isFavorite(String favoriteId) {
    return _favorites.containsKey(favoriteId);
  }
}
