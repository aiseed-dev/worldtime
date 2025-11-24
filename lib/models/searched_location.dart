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
}
