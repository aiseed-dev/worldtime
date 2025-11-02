class SearchedLocation {
  final String id; // "Asia/Tokyo"
  final String name; //"東京"
  final String countryCode;
  final String countryName; // "日本"

  SearchedLocation({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.countryName,
  });

  factory SearchedLocation.fromJson(Map<String, dynamic> json) {
    return SearchedLocation(
      id: json['id'],
      name: json['name'] ?? '',
      countryCode: json['country_code'] ?? '',
      countryName: json['country_name'] ?? '',
    );
  }
}