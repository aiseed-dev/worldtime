import 'dart:io';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import 'package:worldtime/features/location/models/searched_location.dart';

/// 検索用データベースヘルパー（読み取り専用）
class SearchDatabaseHelper {
  static final SearchDatabaseHelper instance = SearchDatabaseHelper._internal();

  SearchDatabaseHelper._internal();

  factory SearchDatabaseHelper() => instance;

  static Database? _database;
  static const String _dbName = 'searchable_locations.db';
  static const String _assetPath = 'assets/databases/$_dbName';

  /// データベースインスタンスを取得
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// データベースを初期化
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    debugPrint('Search database path: $path');

    // データベースファイルが存在しない場合、assetsからコピー
    final exists = await databaseExists(path);
    if (!exists) {
      debugPrint('Search database not found, copying from assets...');
      await _copyDatabaseFromAssets(path);
    }

    // バージョン管理なしで開く（読み取り専用データベースのため）
    return await openDatabase(path);
  }

  /// assetsからデータベースをコピー
  Future<void> _copyDatabaseFromAssets(String path) async {
    try {
      // assetsからデータベースファイルを読み込み
      final ByteData data = await rootBundle.load(_assetPath);
      final List<int> bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      // ディレクトリが存在しない場合は作成
      final directory = Directory(dirname(path));
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // ファイルに書き込み
      await File(path).writeAsBytes(bytes, flush: true);
      debugPrint('Search database copied successfully');
    } catch (e) {
      debugPrint('Error copying search database: $e');
      rethrow;
    }
  }

  /// 全ての検索可能な地点を取得
  Future<List<SearchedLocation>> getAllLocations() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'searchable_locations',
        orderBy: 'ROWID', // JSONの順序を維持（pyucaソート済み）
      );

      return maps.map((map) => SearchedLocation.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Error getting all locations: $e');
      rethrow;
    }
  }

  /// 地点を検索（日本語・英語両対応）
  Future<List<SearchedLocation>> searchLocations(String query) async {
    if (query.isEmpty) {
      return getAllLocations();
    }

    try {
      final db = await database;
      final searchPattern = '%$query%';

      final List<Map<String, dynamic>> maps = await db.query(
        'searchable_locations',
        where: '''
          name LIKE ? OR 
          country_name LIKE ? OR 
          name_en LIKE ? OR 
          country_name_en LIKE ?
        ''',
        whereArgs: [searchPattern, searchPattern, searchPattern, searchPattern],
        orderBy: 'ROWID',
      );

      return maps.map((map) => SearchedLocation.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Error searching locations: $e');
      rethrow;
    }
  }

  /// 国コードで地点を取得
  Future<List<SearchedLocation>> getLocationsByCountry(
    String countryCode,
  ) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'searchable_locations',
        where: 'country_code = ?',
        whereArgs: [countryCode],
        orderBy: 'ROWID',
      );

      return maps.map((map) => SearchedLocation.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Error getting locations by country: $e');
      rethrow;
    }
  }

  /// データベースを閉じる
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      debugPrint('Search database closed');
    }
  }

  /// データベースを削除（再初期化用）
  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    if (await databaseExists(path)) {
      await close();
      await File(path).delete();
      debugPrint('Search database deleted');
    }
  }
}
