// Web 向けのデータベース初期化。
//
// sqflite_common_ffi_web（SQLite の WASM 実装）を使用する。
// 実行には `dart run sqflite_common_ffi_web:setup` で生成される
// web/sqflite_sw.js と web/sqlite3.wasm が必要。
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// グローバルな databaseFactory を Web 用（WASM）に設定する。
Future<void> initDatabaseFactory() async {
  databaseFactory = databaseFactoryFfiWeb;
}

/// アセットから読み込んだバイト列をデータベースとして取り込む。
/// Web ではファイルシステムがないため、ファクトリ経由で書き込む
/// （IndexedDB 上に永続化される）。
Future<void> writeDatabaseFile(String path, Uint8List bytes) async {
  await databaseFactory.writeDatabaseBytes(path, bytes);
}
