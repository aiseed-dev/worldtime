// lib/services/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import 'dart:io';
import '../models/reminder.dart';
import '../models/favorite_data.dart';

// デスクトップ対応
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;
  static bool _isInitialized = false;

  DatabaseHelper._internal();

  factory DatabaseHelper() => instance;

  /// デスクトッププラットフォームの初期化
  static void initializeFfi() {
    if (_isInitialized) return;

    // デスクトッププラットフォーム（Windows, Linux, macOS）の場合
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    _isInitialized = true;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // デスクトッププラットフォームの初期化を確認
    initializeFfi();

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'reminders.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // リマインダーテーブル
    await db.execute('''
      CREATE TABLE reminders (
        eventTimeMillis INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        memo TEXT,
        locations TEXT NOT NULL,
        createdAt INTEGER NOT NULL
      )
    ''');

    // イベント時刻でソートするためのインデックス
    await db.execute('''
      CREATE INDEX idx_event_time ON reminders(eventTimeMillis)
    ''');

    // 通知スケジュールテーブル
    await db.execute('''
      CREATE TABLE notification_schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        notifyTimeMillis INTEGER NOT NULL,
        eventTimeMillis INTEGER NOT NULL,
        notifyBeforeMillis INTEGER NOT NULL,
        FOREIGN KEY (eventTimeMillis) REFERENCES reminders(eventTimeMillis) ON DELETE CASCADE
      )
    ''');

    // 通知時刻で検索するためのインデックス
    await db.execute('''
      CREATE INDEX idx_notify_time ON notification_schedules(notifyTimeMillis)
    ''');

    // イベント時刻でグループ化するためのインデックス
    await db.execute('''
      CREATE INDEX idx_event_ref ON notification_schedules(eventTimeMillis)
    ''');
  }

  /// リマインダーを挿入（同じ時刻の場合は+1ミリ秒）
  Future<int> insertReminder(Reminder reminder) async {
    final db = await database;

    // eventTimeMillis の重複チェックと調整
    int eventTime = reminder.eventTimeMillis;
    while (await _eventTimeExists(db, eventTime)) {
      eventTime++; // +1ミリ秒
    }

    // リマインダー本体を挿入
    await db.insert(
      'reminders',
      {
        'eventTimeMillis': eventTime,
        'name': reminder.name,
        'memo': reminder.memo,
        'locations': jsonEncode(reminder.locations.map((l) => l.toJson()).toList()),
        'createdAt': reminder.createdAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // 通知スケジュールを挿入
    for (final beforeMillis in reminder.notifyBeforeMillis) {
      final notifyTime = eventTime - beforeMillis;
      await db.insert('notification_schedules', {
        'notifyTimeMillis': notifyTime,
        'eventTimeMillis': eventTime,
        'notifyBeforeMillis': beforeMillis,
      });
    }

    return eventTime;
  }

  /// eventTimeMillis が既に存在するかチェック
  Future<bool> _eventTimeExists(Database db, int eventTimeMillis) async {
    final result = await db.query(
      'reminders',
      where: 'eventTimeMillis = ?',
      whereArgs: [eventTimeMillis],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  /// リマインダーを更新（削除して新規作成）
  Future<int> updateReminder(int oldEventTimeMillis, Reminder newReminder) async {
    await deleteReminder(oldEventTimeMillis);
    return await insertReminder(newReminder);
  }

  /// リマインダーを削除
  Future<void> deleteReminder(int eventTimeMillis) async {
    final db = await database;

    // 通知スケジュールも自動削除される（CASCADE）
    await db.delete(
      'reminders',
      where: 'eventTimeMillis = ?',
      whereArgs: [eventTimeMillis],
    );
  }

  /// 特定のリマインダーを取得
  Future<Reminder?> getReminder(int eventTimeMillis) async {
    final db = await database;

    final reminderMaps = await db.query(
      'reminders',
      where: 'eventTimeMillis = ?',
      whereArgs: [eventTimeMillis],
      limit: 1,
    );

    if (reminderMaps.isEmpty) return null;

    final reminderMap = reminderMaps.first;

    // 通知スケジュールを取得
    final scheduleMaps = await db.query(
      'notification_schedules',
      where: 'eventTimeMillis = ?',
      whereArgs: [eventTimeMillis],
      orderBy: 'notifyBeforeMillis DESC',
    );

    final notifyBeforeMillis = scheduleMaps
        .map((s) => s['notifyBeforeMillis'] as int)
        .toList();

    return _reminderFromMap(reminderMap, notifyBeforeMillis);
  }

  /// 全リマインダーを取得（eventTimeMillis順）
  Future<List<Reminder>> getAllReminders({bool ascending = true}) async {
    final db = await database;

    final reminderMaps = await db.query(
      'reminders',
      orderBy: 'eventTimeMillis ${ascending ? 'ASC' : 'DESC'}',
    );

    final reminders = <Reminder>[];
    for (final map in reminderMaps) {
      final eventTime = map['eventTimeMillis'] as int;

      // 各リマインダーの通知スケジュールを取得
      final scheduleMaps = await db.query(
        'notification_schedules',
        where: 'eventTimeMillis = ?',
        whereArgs: [eventTime],
        orderBy: 'notifyBeforeMillis DESC',
      );

      final notifyBeforeMillis = scheduleMaps
          .map((s) => s['notifyBeforeMillis'] as int)
          .toList();

      reminders.add(_reminderFromMap(map, notifyBeforeMillis));
    }

    return reminders;
  }

  /// 期間指定でリマインダーを取得
  Future<List<Reminder>> getRemindersByRange({
    required int startMillis,
    required int endMillis,
  }) async {
    final db = await database;

    final reminderMaps = await db.query(
      'reminders',
      where: 'eventTimeMillis >= ? AND eventTimeMillis <= ?',
      whereArgs: [startMillis, endMillis],
      orderBy: 'eventTimeMillis ASC',
    );

    final reminders = <Reminder>[];
    for (final map in reminderMaps) {
      final eventTime = map['eventTimeMillis'] as int;

      final scheduleMaps = await db.query(
        'notification_schedules',
        where: 'eventTimeMillis = ?',
        whereArgs: [eventTime],
        orderBy: 'notifyBeforeMillis DESC',
      );

      final notifyBeforeMillis = scheduleMaps
          .map((s) => s['notifyBeforeMillis'] as int)
          .toList();

      reminders.add(_reminderFromMap(map, notifyBeforeMillis));
    }

    return reminders;
  }

  /// 通知すべきリマインダーを取得（効率的なクエリ）
  Future<List<Map<String, dynamic>>> getPendingNotifications(int currentTimeMillis) async {
    final db = await database;

    // 通知時刻が現在時刻以下のものを取得
    final results = await db.rawQuery('''
      SELECT 
        n.notifyTimeMillis,
        n.eventTimeMillis,
        n.notifyBeforeMillis,
        r.name,
        r.memo,
        r.locations
      FROM notification_schedules n
      INNER JOIN reminders r ON n.eventTimeMillis = r.eventTimeMillis
      WHERE n.notifyTimeMillis <= ?
      ORDER BY n.notifyTimeMillis ASC
    ''', [currentTimeMillis]);

    return results;
  }

  /// データベースをクリア（テスト用）
  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('notification_schedules');
    await db.delete('reminders');
  }

  /// Mapからリマインダーオブジェクトを作成
  Reminder _reminderFromMap(Map<String, dynamic> map, List<int> notifyBeforeMillis) {
    final locationsJson = jsonDecode(map['locations'] as String) as List;
    final locations = locationsJson
        .map((l) => FavoriteData.fromJson(l as Map<String, dynamic>))
        .toList();

    return Reminder(
      eventTimeMillis: map['eventTimeMillis'] as int,
      name: map['name'] as String,
      memo: map['memo'] as String?,
      locations: locations,
      notifyBeforeMillis: notifyBeforeMillis,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }
}