// lib/models/alarm.dart
import '../services/favorite_service.dart';

class Alarm {
  final String id;
  final String name;
  final int triggerTimeMillis; // アラームが鳴る時刻（エポックからのミリ秒）
  final List<FavoriteData> locations; // スナップショット方式
  final bool enabled;
  final DateTime createdAt;

  Alarm({
    required this.id,
    required this.name,
    required this.triggerTimeMillis,
    required this.locations,
    this.enabled = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// アラームが過去の時刻かどうか
  bool get isPast {
    return DateTime.now().millisecondsSinceEpoch > triggerTimeMillis;
  }

  /// アラームまでの残り時間（ミリ秒）
  int get remainingMillis {
    return triggerTimeMillis - DateTime.now().millisecondsSinceEpoch;
  }

  /// アラームまでの残り時間をテキストで取得
  String get remainingTimeText {
    if (isPast) return '期限切れ';

    final duration = Duration(milliseconds: remainingMillis);
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;

    if (days > 0) {
      return '${days}日${hours}時間後';
    } else if (hours > 0) {
      return '${hours}時間${minutes}分後';
    } else {
      return '${minutes}分後';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'triggerTimeMillis': triggerTimeMillis,
    'locations': locations.map((loc) => loc.toJson()).toList(),
    'enabled': enabled,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Alarm.fromJson(Map<String, dynamic> json) => Alarm(
    id: json['id'],
    name: json['name'],
    triggerTimeMillis: json['triggerTimeMillis'],
    locations: (json['locations'] as List)
        .map((loc) => FavoriteData.fromJson(loc))
        .toList(),
    enabled: json['enabled'] ?? true,
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : DateTime.now(),
  );

  Alarm copyWith({
    String? id,
    String? name,
    int? triggerTimeMillis,
    List<FavoriteData>? locations,
    bool? enabled,
    DateTime? createdAt,
  }) {
    return Alarm(
      id: id ?? this.id,
      name: name ?? this.name,
      triggerTimeMillis: triggerTimeMillis ?? this.triggerTimeMillis,
      locations: locations ?? this.locations,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}