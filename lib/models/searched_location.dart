class SearchedLocation {
  final String id; // "Asia/Tokyo"
  final String name; //"東京"
  final String countryCode;
  final String countryName; // "日本"
  final String nameEn; // "Tokyo"
  final String countryNameEn; // "Japan"

  SearchedLocation({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.countryName,
    required this.nameEn,
    required this.countryNameEn,
  });

  factory SearchedLocation.fromJson(Map<String, dynamic> json) {
    return SearchedLocation(
      id: json['id'],
      name: json['name'] ?? '',
      countryCode: json['country_code'] ?? '',
      countryName: json['country_name'] ?? '',
      nameEn: json['name_en'] ?? '',
      countryNameEn: json['country_name_en'] ?? '',
    );
  }

  /// SQLiteのMapから作成
  factory SearchedLocation.fromMap(Map<String, dynamic> map) {
    return SearchedLocation(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      countryCode: map['country_code'] as String? ?? '',
      countryName: map['country_name'] as String? ?? '',
      nameEn: map['name_en'] as String? ?? '',
      countryNameEn: map['country_name_en'] as String? ?? '',
    );
  }
}
