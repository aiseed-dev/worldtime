class LocationData {
  final String id;
  final String name;
  final String nameEn;
  final String timezone;
  final String countryCode;
  final String countryName;
  final String countryNameEn;
  final String stateName;
  final String stateNameEn;
  final double lat;
  final double lon;
  final double? elevation; // 標高（メートル）
  final String note1;
  final String note2;
  final String note3;

  LocationData({
    required this.id,
    required this.name,
    required this.timezone,
    required this.countryCode,
    required this.countryName,
    required this.countryNameEn,
    required this.nameEn,
    required this.stateName,
    required this.stateNameEn,
    required this.lat,
    required this.lon,
    this.elevation,
    required this.note1,
    required this.note2,
    required this.note3,
  });

  /// JSONからLocationDataを生成
  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      id: json['id'] as String,
      name: json['name'] as String,
      timezone: json['timezone'] as String,
      countryCode: json['country_code'] as String,
      countryName: json['country_name'] as String,
      countryNameEn: json['country_name_en'] as String? ?? '',
      nameEn: json['name_en'] as String,
      stateName: json['state_name'] as String? ?? '',
      stateNameEn: json['state_name_en'] as String? ?? '',
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      elevation: json['elevation'] != null
          ? (json['elevation'] as num).toDouble()
          : null,
      note1: json['note1'] as String? ?? '',
      note2: json['note2'] as String? ?? '',
      note3: json['note3'] as String? ?? '',
    );
  }

  /// LocationDataをJSONに変換
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'timezone': timezone,
      'country_code': countryCode,
      'country_name': countryName,
      'country_name_en': countryNameEn,
      'name_en': nameEn,
      'state_name': stateName,
      'state_name_en': stateNameEn,
      'lat': lat,
      'lon': lon,
      'elevation': elevation,
      'note1': note1,
      'note2': note2,
      'note3': note3,
    };
  }
}
