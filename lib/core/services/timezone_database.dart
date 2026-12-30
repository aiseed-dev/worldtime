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

  static Future<void> initialize() async {
    try {
      final data = await rootBundle.load(assetPath);
      tz.initializeDatabase(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } catch (e) {
      debugPrint('tzdata asset の読み込みに失敗、同梱データを使用: $e');
      tz_bundled.initializeTimeZones();
    }
  }
}
