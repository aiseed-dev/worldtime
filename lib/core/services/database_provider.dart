// プラットフォーム別のデータベース初期化を切り替えるエントリポイント。
//
// - ネイティブ（Android/iOS/デスクトップ）: database_provider_io.dart
// - Web: database_provider_web.dart
//
// dart:io を含むネイティブ実装は Web ビルドに含めない（コンパイルエラー回避）。
export 'database_provider_io.dart'
    if (dart.library.js_interop) 'database_provider_web.dart';
