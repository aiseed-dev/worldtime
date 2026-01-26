// lib/services/database_helper.dart
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import 'package:worldtime/features/reminder/models/reminder.dart';

/// データベースヘルパー（SQLiteの操作を担当）
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();

  DatabaseHelper._internal();

  factory DatabaseHelper() => instance;

  static Database? _database;
  static const String _dbName = 'worldclock.db';
  static const int _dbVersion = 2;

  /// データベースインスタンスを取得
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// デスクトップ用のFFI初期化（main.dartから呼び出す）
  static void initializeFfi() {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  /// データベースを初期化
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    debugPrint('Database path: $path');

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// テーブル作成
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        event_time_millis INTEGER NOT NULL,
        name TEXT NOT NULL,
        memo TEXT,
        notify_on_event INTEGER NOT NULL DEFAULT 0,
        notify_before_millis INTEGER,
        notify_before_millis_2 INTEGER,
        location_ids TEXT NOT NULL,
        location_names_ja TEXT NOT NULL,
        location_names_en TEXT NOT NULL,
        timezones TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // インデックス作成（検索高速化）
    await db.execute('''
      CREATE INDEX idx_reminders_event_time 
      ON reminders(event_time_millis)
    ''');

    debugPrint('Database tables created');
  }

  /// データベースアップグレード
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    debugPrint('Database upgrade: $oldVersion -> $newVersion');

    // v1 -> v2: 予備通知カラムを追加
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE reminders ADD COLUMN notify_before_millis_2 INTEGER',
      );
      debugPrint('Added notify_before_millis_2 column');
    }
  }

  /// リマインダーを挿入
  Future<int> insertReminder(Reminder reminder) async {
    final db = await database;
    final id = await db.insert(
      'reminders',
      reminder.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    debugPrint('Inserted reminder with id: $id');
    return id;
  }

  /// リマインダーを更新
  Future<int> updateReminder(Reminder reminder) async {
    if (reminder.id == null) {
      throw ArgumentError('Reminder id cannot be null for update');
    }

    final db = await database;
    final updatedReminder = reminder.copyWith(
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    final count = await db.update(
      'reminders',
      updatedReminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
    debugPrint('Updated reminder id: ${reminder.id}, affected rows: $count');
    return count;
  }

  /// リマインダーを削除
  Future<int> deleteReminder(int id) async {
    final db = await database;
    final count = await db.delete(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
    debugPrint('Deleted reminder id: $id, affected rows: $count');
    return count;
  }

  /// IDでリマインダーを取得
  Future<Reminder?> getReminder(int id) async {
    final db = await database;
    final maps = await db.query(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Reminder.fromMap(maps.first);
  }

  /// 全リマインダーを取得
  Future<List<Reminder>> getAllReminders({bool ascending = true}) async {
    final db = await database;
    final orderBy = ascending
        ? 'event_time_millis ASC'
        : 'event_time_millis DESC';
    final maps = await db.query('reminders', orderBy: orderBy);
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  /// 期間指定でリマインダーを取得
  Future<List<Reminder>> getRemindersByRange({
    required int startMillis,
    required int endMillis,
  }) async {
    final db = await database;
    final maps = await db.query(
      'reminders',
      where: 'event_time_millis >= ? AND event_time_millis < ?',
      whereArgs: [startMillis, endMillis],
      orderBy: 'event_time_millis ASC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  /// 今後のリマインダーを取得
  Future<List<Reminder>> getUpcomingReminders({int? limit}) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final maps = await db.query(
      'reminders',
      where: 'event_time_millis >= ?',
      whereArgs: [now],
      orderBy: 'event_time_millis ASC',
      limit: limit,
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  /// 過去のリマインダーを取得
  Future<List<Reminder>> getPastReminders({int? limit}) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final maps = await db.query(
      'reminders',
      where: 'event_time_millis < ?',
      whereArgs: [now],
      orderBy: 'event_time_millis DESC',
      limit: limit,
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  /// 地点名で検索（日本語）
  Future<List<Reminder>> searchByLocationJa(String query) async {
    final db = await database;
    final maps = await db.query(
      'reminders',
      where: 'location_names_ja LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'event_time_millis ASC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  /// 地点名で検索（英語）
  Future<List<Reminder>> searchByLocationEn(String query) async {
    final db = await database;
    final maps = await db.query(
      'reminders',
      where: 'location_names_en LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'event_time_millis ASC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  /// リマインダー名で検索
  Future<List<Reminder>> searchByName(String query) async {
    final db = await database;
    final maps = await db.query(
      'reminders',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'event_time_millis ASC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  /// リマインダー数を取得
  Future<int> getReminderCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM reminders');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// データベースをクリア（デバッグ用）
  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('reminders');
    debugPrint('Database cleared');
  }

  /// データベースを閉じる
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      debugPrint('Database closed');
    }
  }
}
