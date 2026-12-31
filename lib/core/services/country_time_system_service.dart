import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:worldtime/core/services/timezone_notes_service.dart';

/// 国の時刻の制度（誰が決めるか、もとになる法律、例外の地域など）
class CountryTimeSystem {
  final List<TimezoneNote> points;

  /// 出典の名前
  final List<String> sources;

  /// 内容を確かめた日（yyyy-MM-dd）
  final String checked;

  const CountryTimeSystem(this.points, this.sources, this.checked);
}

/// 国の時刻の制度の説明
///
/// 法令や政府のページで確かめた国だけ。ない国では null を返す。
class CountryTimeSystemService {
  CountryTimeSystemService._();

  static const String assetPath = 'assets/timezone/country_systems_ja.json';

  static Map<String, CountryTimeSystem>? _cache;

  static Future<CountryTimeSystem?> systemOf(String countryCode) async =>
      (_cache ??= await _load())[countryCode];

  static Future<Map<String, CountryTimeSystem>> _load() async {
    try {
      final json =
          jsonDecode(await rootBundle.loadString(assetPath))
              as Map<String, dynamic>;
      final checked = json['checked'] as String;
      return (json['countries'] as Map<String, dynamic>).map(
        (code, country) => MapEntry(
          code,
          CountryTimeSystem(
            [
              for (final p in country['points'] as List)
                TimezoneNote(p['title'] as String, p['text'] as String),
            ],
            [for (final s in country['sources'] as List) s['name'] as String],
            checked,
          ),
        ),
      );
    } catch (e) {
      debugPrint('国の制度の説明の読み込みに失敗: $e');
      return const {};
    }
  }
}
