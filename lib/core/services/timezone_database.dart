import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest_all.dart' as tz_bundled;
import 'package:timezone/timezone.dart' as tz;

/// タイムゾーンデータベースの初期化
///
/// timezone パッケージ同梱の tzdata は更新が遅れることがあり、
/// flutter_local_notifications の依存制約でパッケージも上げられないため、
/// scripts/update_tzdata.sh で生成した最新の tzdata を asset から読み込む。
/// 読み込めない場合はパッケージ同梱のデータにフォールバックする。
class TimezoneDatabase {
  TimezoneDatabase._();

  static const String assetPath = 'assets/timezone/latest_all.tzf';
  static const String versionAssetPath = 'assets/timezone/VERSION';

  /// 使っている tzdata の版（例: 2026f）。同梱データを使っているときは null
  static String? get version => _version;
  static String? _version;

  static Future<void> initialize() async {
    try {
      final data = await rootBundle.load(assetPath);
      tz.initializeDatabase(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } catch (e) {
      _version = null;
      debugPrint('tzdata asset の読み込みに失敗、同梱データを使用: $e');
      tz_bundled.initializeTimeZones();
      return;
    }

    try {
      _version = (await rootBundle.loadString(versionAssetPath)).trim();
    } catch (e) {
      _version = null;
      debugPrint('tzdata の版の読み込みに失敗: $e');
    }
  }
}
