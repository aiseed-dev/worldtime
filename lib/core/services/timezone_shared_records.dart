import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 記録をほかの地点と共有している地点
///
/// タイムゾーンデータでは、1970 年以後の時刻が同じ地点を 1 つの記録にまとめている
/// （例: ストックホルムはベルリンの記録）。1970 年より前は実際と違うことがあるため、
/// 歴史を見せるときは、どこの記録かを必ず示す。
class TimezoneSharedRecords {
  TimezoneSharedRecords._();

  /// scripts/update_tzdata.sh がデータベースと一緒に作る
  static const String assetPath = 'assets/timezone/shared_records.json';

  static Map<String, String>? _cache;

  /// 記録の元の地点の名前（例: ベルリン（ドイツ））。自分の記録があれば null
  static Future<String?> sourceNameOf(String timezone) async {
    final source = (_cache ??= await _load())[timezone];
    if (source == null) return null;
    try {
      final json =
          jsonDecode(
                await rootBundle.loadString('assets/locations/$source.json'),
              )
              as Map<String, dynamic>;
      return '${json['name']}（${json['country_name']}）';
    } catch (_) {
      return source;
    }
  }

  static Future<Map<String, String>> _load() async {
    try {
      return (jsonDecode(await rootBundle.loadString(assetPath)) as Map)
          .cast<String, String>();
    } catch (e) {
      debugPrint('記録の共有の一覧の読み込みに失敗: $e');
      return const {};
    }
  }
}
