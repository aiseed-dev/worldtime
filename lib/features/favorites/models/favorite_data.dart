import 'package:worldtime/features/location/models/location_data.dart';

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
  final double? elevation; // 標高（メートル）
  final String? memo;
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
    this.elevation,
    this.memo,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// 標高だけを差し替えたコピー
  FavoriteData withElevation(double? elevation) => FavoriteData(
    id: id,
    name: name,
    nameEn: nameEn,
    countryCode: countryCode,
    address: address,
    addressEn: addressEn,
    timezone: timezone,
    latitude: latitude,
    longitude: longitude,
    elevation: elevation,
    memo: memo,
    createdAt: createdAt,
  );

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
    'elevation': elevation,
    'memo': memo,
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
    elevation: json['elevation'] != null
        ? (json['elevation'] as num).toDouble()
        : null,
    memo: json['memo'],
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : DateTime.now(),
  );

  /// LocationDataオブジェクトから変換
  factory FavoriteData.fromLocationDataObject(LocationData locationData) {
    final address = _buildAddressFromLocationData(locationData);
    final addressEn = _buildAddressEnFromLocationData(locationData);
    final memo = _buildMemoFromLocationData(locationData);

    return FavoriteData(
      id: locationData.id,
      name: locationData.name,
      nameEn: locationData.nameEn.isNotEmpty ? locationData.nameEn : null,
      countryCode: locationData.countryCode.isNotEmpty
          ? locationData.countryCode
          : null,
      address: address,
      addressEn: addressEn,
      timezone: locationData.timezone,
      latitude: locationData.lat,
      longitude: locationData.lon,
      elevation: locationData.elevation,
      memo: memo,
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

  static String? _buildAddressEnFromLocationData(LocationData locationData) {
    final parts = <String>[];
    // 英語では州, 国の順
    if (locationData.stateNameEn.isNotEmpty) {
      parts.add(locationData.stateNameEn);
    }
    if (locationData.countryNameEn.isNotEmpty) {
      parts.add(locationData.countryNameEn);
    }
    return parts.isNotEmpty ? parts.join(', ') : null;
  }

  static String? _buildMemoFromLocationData(LocationData locationData) {
    final notes = <String>[];
    if (locationData.note1.isNotEmpty) {
      notes.add(locationData.note1);
    }
    if (locationData.note2.isNotEmpty) {
      notes.add(locationData.note2);
    }
    if (locationData.note3.isNotEmpty) {
      notes.add(locationData.note3);
    }
    return notes.isNotEmpty ? notes.join('\n') : null;
  }

  /// assets/locations/の個別データから変換
  factory FavoriteData.fromLocationData(Map<String, dynamic> locationData) {
    final countryName = locationData['country_name'] ?? '';
    final stateName = locationData['state_name'] ?? '';
    final address = stateName.isNotEmpty
        ? '$countryName $stateName'
        : countryName;

    // 英語の住所を構築（州, 国の順）
    final countryNameEn = locationData['country_name_en'] ?? '';
    final stateNameEn = locationData['state_name_en'] ?? '';
    final addressEn = stateNameEn.isNotEmpty
        ? '$stateNameEn, $countryNameEn'
        : countryNameEn;

    return FavoriteData(
      id: locationData['id'],
      name: locationData['name'] ?? locationData['name_en'] ?? '',
      nameEn: locationData['name_en'],
      countryCode: locationData['country_code'],
      address: address.isNotEmpty ? address : null,
      addressEn: addressEn.isNotEmpty ? addressEn : null,
      timezone: locationData['timezone'],
      latitude: (locationData['lat'] as num).toDouble(),
      longitude: (locationData['lon'] as num).toDouble(),
      elevation: locationData['elevation'] != null
          ? (locationData['elevation'] as num).toDouble()
          : null,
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
      // GeoNames APIはSRTM標高データを含む場合がある
      elevation: geoData['srtm3'] != null
          ? (geoData['srtm3'] as num).toDouble()
          : (geoData['elevation'] != null
              ? (geoData['elevation'] as num).toDouble()
              : null),
    );
  }

  /// 地図から手動入力用（将来実装）
  factory FavoriteData.fromManualInput({
    required String name,
    required String timezone,
    required double latitude,
    required double longitude,
    double? elevation,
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
      elevation: elevation,
    );
  }
}
