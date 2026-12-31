import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 変更の経緯の説明
class TimezoneNote {
  final String title;
  final String text;

  const TimezoneNote(this.title, this.text);
}

/// tzdata の注釈をもとにした、地点ごとの説明
///
/// 説明のある地点は一部だけ。ない地点では空のリストを返す。
class TimezoneNotesService {
  TimezoneNotesService._();

  static const String assetPath = 'assets/timezone/history_notes_ja.json';

  static Map<String, List<TimezoneNote>>? _cache;

  static Future<List<TimezoneNote>> notesFor(String timezone) async =>
      (_cache ??= await _load())[timezone] ?? const [];

  static Future<Map<String, List<TimezoneNote>>> _load() async {
    try {
      final json =
          jsonDecode(await rootBundle.loadString(assetPath))
              as Map<String, dynamic>;
      return (json['notes'] as Map<String, dynamic>).map(
        (zone, notes) => MapEntry(zone, [
          for (final note in notes as List)
            TimezoneNote(note['title'] as String, note['text'] as String),
        ]),
      );
    } catch (e) {
      debugPrint('変更の説明の読み込みに失敗: $e');
      return const {};
    }
  }
}
