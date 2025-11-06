// lib/models/reminder.dart
import '../models/favorite_data.dart';

class Reminder {
  final int eventTimeMillis;          // イベント時刻（主キー、エポックからのミリ秒）
  final String name;                   // リマインダー名
  final String? memo;                  // メモ
  final List<FavoriteData> locations;  // スナップショット方式
  final List<int> notifyBeforeMillis;  // 通知タイミング（イベント前のミリ秒）
  final DateTime createdAt;            // 作成日時

  Reminder({
    required this.eventTimeMillis,
    required this.name,
    this.memo,
    required this.locations,
    this.notifyBeforeMillis = const [],  // デフォルトは通知なし
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// イベントが過去かどうか
  bool get isPast {
    return DateTime.now().millisecondsSinceEpoch > eventTimeMillis;
  }

  /// イベントまでの残り時間（ミリ秒）
  int get remainingMillis {
    return eventTimeMillis - DateTime.now().millisecondsSinceEpoch;
  }

  /// イベントまでの残り時間をテキストで取得
  String get remainingTimeText {
    if (isPast) {
      // 過去の場合
      final duration = Duration(milliseconds: -remainingMillis);
      final days = duration.inDays;
      if (days > 0) return '${days}日前';
      final hours = duration.inHours;
      if (hours > 0) return '${hours}時間前';
      final minutes = duration.inMinutes;
      return '${minutes}分前';
    }

    // 未来の場合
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

  /// 次の通知時刻を取得（まだ通知していない最も近い通知）
  int? get nextNotifyTimeMillis {
    if (notifyBeforeMillis.isEmpty) return null;

    final now = DateTime.now().millisecondsSinceEpoch;

    // 通知時刻のリストを作成（イベント時刻 - 事前通知時間）
    final notifyTimes = notifyBeforeMillis
        .map((before) => eventTimeMillis - before)
        .where((time) => time > now)  // 未来の通知のみ
        .toList()
      ..sort();  // 昇順ソート

    return notifyTimes.isEmpty ? null : notifyTimes.first;
  }

  /// 通知が設定されているか
  bool get hasNotification {
    return notifyBeforeMillis.isNotEmpty;
  }

  Map<String, dynamic> toJson() => {
    'eventTimeMillis': eventTimeMillis,
    'name': name,
    'memo': memo,
    'locations': locations.map((loc) => loc.toJson()).toList(),
    'notifyBeforeMillis': notifyBeforeMillis,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
    eventTimeMillis: json['eventTimeMillis'],
    name: json['name'],
    memo: json['memo'],
    locations: (json['locations'] as List)
        .map((loc) => FavoriteData.fromJson(loc))
        .toList(),
    notifyBeforeMillis: (json['notifyBeforeMillis'] as List?)
        ?.map((e) => e as int)
        .toList() ?? [],
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'])
        : DateTime.now(),
  );

  Reminder copyWith({
    int? eventTimeMillis,
    String? name,
    String? memo,
    List<FavoriteData>? locations,
    List<int>? notifyBeforeMillis,
    DateTime? createdAt,
  }) {
    return Reminder(
      eventTimeMillis: eventTimeMillis ?? this.eventTimeMillis,
      name: name ?? this.name,
      memo: memo ?? this.memo,
      locations: locations ?? this.locations,
      notifyBeforeMillis: notifyBeforeMillis ?? this.notifyBeforeMillis,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}