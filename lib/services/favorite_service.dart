// lib/services/favorite_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/location_data.dart';
import '../services/location_service.dart';

/// お気に入りデータ
class FavoriteData {
  final String id;
  final String name;
  final String? nameEn;
  final String? countryCode;
  final String? address;
  final String? addressEn;
  final String timezone;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  FavoriteData({
    required this.id,
    required this.name,
    this.nameEn,
    this.countryCode,
    this.address,
    this.addressEn,
    required this.timezone,
    required this.latitude,
    required this.longitude,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nameEn': nameEn,
    'countryCode': countryCode,
    'address': address,
    'addressEn': addressEn,
    'timezone': timezone,
    'latitude': latitude,
    'longitude': longitude,
    'createdAt': createdAt.toIso8601String(),
  };

  factory FavoriteData.fromJson(Map<String, dynamic> json) => FavoriteData(
    id: json['id'],
    name: json['name'],
    nameEn: json['nameEn'],
    countryCode: json['countryCode'],
    address: json['address'],
    addressEn: json['addressEn'],
    timezone: json['timezone'],
    latitude: json['latitude'],
    longitude: json['longitude'],
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : DateTime.now(),
  );

  /// LocationDataオブジェクトから変換
  factory FavoriteData.fromLocationDataObject(LocationData locationData) {
    final address = _buildAddressFromLocationData(locationData);

    return FavoriteData(
      id: locationData.id,
      name: locationData.name,
      nameEn: locationData.nameEn.isNotEmpty ? locationData.nameEn : null,
      countryCode:
      locationData.countryCode.isNotEmpty ? locationData.countryCode : null,
      address: address,
      addressEn: address,
      timezone: locationData.timezone,
      latitude: locationData.lat,
      longitude: locationData.lon,
    );
  }

  static String? _buildAddressFromLocationData(LocationData locationData) {
    final parts = <String>[];
    if (locationData.countryName.isNotEmpty) {
      parts.add(locationData.countryName);
    }
    if (locationData.stateName.isNotEmpty) {
      parts.add(locationData.stateName);
    }
    return parts.isNotEmpty ? parts.join(' ') : null;
  }

  /// assets/locations/の個別データから変換
  factory FavoriteData.fromLocationData(Map<String, dynamic> locationData) {
    final countryName = locationData['country_name'] ?? '';
    final stateName = locationData['state_name'] ?? '';
    final address =
    stateName.isNotEmpty ? '$countryName $stateName' : countryName;

    return FavoriteData(
      id: locationData['id'],
      name: locationData['name'] ?? locationData['name_en'] ?? '',
      nameEn: locationData['name_en'],
      countryCode: locationData['country_code'],
      address: address.isNotEmpty ? address : null,
      addressEn: address.isNotEmpty ? address : null,
      timezone: locationData['timezone'],
      latitude: (locationData['lat'] as num).toDouble(),
      longitude: (locationData['lon'] as num).toDouble(),
    );
  }

  /// GeoNamesデータから変換
  factory FavoriteData.fromGeoNames(Map<String, dynamic> geoData) {
    return FavoriteData(
      id: 'geonames:${geoData['geonameId']}',
      name: geoData['name'],
      nameEn: geoData['asciiName'],
      countryCode: geoData['countryCode'],
      address: geoData['adminName1'],
      addressEn: geoData['adminName1'],
      timezone: geoData['timezone']['timeZoneId'],
      latitude: (geoData['lat'] as num).toDouble(),
      longitude: (geoData['lng'] as num).toDouble(),
    );
  }

  /// 地図から手動入力用（将来実装）
  factory FavoriteData.fromManualInput({
    required String name,
    required String timezone,
    required double latitude,
    required double longitude,
    String? countryCode,
    String? address,
  }) {
    final id =
        'manual:${latitude.toStringAsFixed(5)},${longitude.toStringAsFixed(5)}';

    return FavoriteData(
      id: id,
      name: name,
      nameEn: null,
      countryCode: countryCode,
      address: address,
      addressEn: null,
      timezone: timezone,
      latitude: latitude,
      longitude: longitude,
    );
  }
}

/// お気に入り管理サービス（メモリベース、同期処理）
class FavoriteService {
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
        print('Error loading favorites: $e');
      }
    }

    // お気に入りの順序を読み込み
    final favoriteIds = prefs.getStringList(_favoriteIdsKey) ?? [];
    _favoriteIds.clear();
    _favoriteIds.addAll(favoriteIds);

    // データがない場合はデフォルトを設定
    if (!hasData || _favorites.isEmpty) {
      await _setDefaultFavorites();
    }

    _isInitialized = true;
  }

  /// デフォルトのお気に入りを設定
  Future<void> _setDefaultFavorites() async {
    final locationService = LocationService.instance;

    for (final locationId in _defaultFavoriteIds) {
      try {
        final locationData =
        await locationService.getLocationData(locationId);
        final favoriteData =
        FavoriteData.fromLocationDataObject(locationData);

        _favorites[favoriteData.id] = favoriteData;
        _favoriteIds.add(favoriteData.id);
      } catch (e) {
        print('Error loading default favorite $locationId: $e');
      }
    }
    _save();
  }

  // 変更フラグ
  bool _hasChanges = false;

  /// 変更があったかチェック（リセットしない）
  bool hasChanges() {
    return _hasChanges;
  }

  /// フラグをリセット
  void resetChanges() {
    _hasChanges = false;
  }

  /// SharedPreferencesに保存
  void _save() {
    _hasChanges = true;
    SharedPreferences.getInstance().then((prefs) {
      // お気に入りを保存
      final map = _favorites.map((key, value) => MapEntry(key, value.toJson()));
      prefs.setString(_favoritesKey, jsonEncode(map));

      // 順序を保存
      prefs.setStringList(_favoriteIdsKey, _favoriteIds);
    });
  }

  List<String> get favoriteIds => _favoriteIds;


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
    _favoriteIds.clear();
    _favoriteIds.addAll(orderedIds);
    _save();
  }

  /// 特定のお気に入りが存在するか
  bool isFavorite(String favoriteId) {
    return _favorites.containsKey(favoriteId);
  }
}