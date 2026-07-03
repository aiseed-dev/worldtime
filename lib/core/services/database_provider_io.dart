// ネイティブ（Android/iOS/Windows/macOS/Linux）向けのデータベース初期化。
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' show dirname;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// グローバルな databaseFactory を各プラットフォームに合わせて設定する。
///
/// デスクトップは FFI 実装を使い、モバイルは標準の sqflite をそのまま使う。
Future<void> initDatabaseFactory() async {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  // Android / iOS はデフォルトの sqflite ファクトリをそのまま使用（何もしない）
}

/// アセットから読み込んだバイト列をデータベースファイルとして書き出す。
/// ネイティブではファイルシステムに直接書き込む。
Future<void> writeDatabaseFile(String path, Uint8List bytes) async {
  final directory = Directory(dirname(path));
  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }
  await File(path).writeAsBytes(bytes, flush: true);
}
