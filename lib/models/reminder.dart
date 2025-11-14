// lib/models/reminder.dart

/// リマインダーデータモデル
class Reminder {
  final int? id;
  final int eventTimeMillis;
  final String name;
  final String? memo;
  final bool notifyOnEvent;
  final int? notifyBeforeMillis;
  final List<String> locationIds;
  final List<String> locationNamesJa;
  final List<String> locationNamesEn;
  final List<String> timezones;
  final int createdAt;
  final int updatedAt;

  Reminder({
    this.id,
    required this.eventTimeMillis,
    required this.name,
    this.memo,
    this.notifyOnEvent = false,
    this.notifyBeforeMillis,
    required this.locationIds,
    required this.locationNamesJa,
    required this.locationNamesEn,
    required this.timezones,
    int? createdAt,
    int? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  /// DBから読み込み
  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'] as int,
      eventTimeMillis: map['event_time_millis'] as int,
      name: map['name'] as String,
      memo: map['memo'] as String?,
      notifyOnEvent: (map['notify_on_event'] as int) == 1,
      notifyBeforeMillis: map['notify_before_millis'] as int?,
      locationIds: (map['location_ids'] as String).split('\t'),
      locationNamesJa: (map['location_names_ja'] as String).split('\t'),
      locationNamesEn: (map['location_names_en'] as String).split('\t'),
      timezones: (map['timezones'] as String).split('\t'),
      createdAt: map['created_at'] as int,
      updatedAt: map['updated_at'] as int,
    );
  }

  /// DBに保存
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'event_time_millis': eventTimeMillis,
      'name': name,
      'memo': memo,
      'notify_on_event': notifyOnEvent ? 1 : 0,
      'notify_before_millis': notifyBeforeMillis,
      'location_ids': locationIds.join('\t'),
      'location_names_ja': locationNamesJa.join('\t'),
      'location_names_en': locationNamesEn.join('\t'),
      'timezones': timezones.join('\t'),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// 更新用のコピー
  Reminder copyWith({
    int? id,
    int? eventTimeMillis,
    String? name,
    String? memo,
    bool? notifyOnEvent,
    int? notifyBeforeMillis,
    List<String>? locationIds,
    List<String>? locationNamesJa,
    List<String>? locationNamesEn,
    List<String>? timezones,
    int? createdAt,
    int? updatedAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      eventTimeMillis: eventTimeMillis ?? this.eventTimeMillis,
      name: name ?? this.name,
      memo: memo ?? this.memo,
      notifyOnEvent: notifyOnEvent ?? this.notifyOnEvent,
      notifyBeforeMillis: notifyBeforeMillis ?? this.notifyBeforeMillis,
      locationIds: locationIds ?? this.locationIds,
      locationNamesJa: locationNamesJa ?? this.locationNamesJa,
      locationNamesEn: locationNamesEn ?? this.locationNamesEn,
      timezones: timezones ?? this.timezones,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// イベントが過去かどうか
  bool get isPast =>
      eventTimeMillis < DateTime.now().millisecondsSinceEpoch;

  /// イベントのDateTime
  DateTime get eventDateTime =>
      DateTime.fromMillisecondsSinceEpoch(eventTimeMillis);

  /// 地点数
  int get locationCount => timezones.length;

  /// 通知があるか（イベント時刻または事前通知）
  bool get hasNotification => notifyOnEvent || notifyBeforeMillis != null;

  /// 事前通知があるか
  bool get hasPreNotification => notifyBeforeMillis != null;

  /// 事前通知時刻（ミリ秒）
  int? get preNotificationTimeMillis {
    if (notifyBeforeMillis == null) return null;
    return eventTimeMillis - notifyBeforeMillis!;
  }

  @override
  String toString() {
    return 'Reminder(id: $id, name: $name, eventTime: $eventDateTime, locations: ${locationNamesJa.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Reminder && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}