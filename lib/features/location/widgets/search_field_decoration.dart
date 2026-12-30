import 'package:flutter/material.dart';

/// AppBar 内の検索欄の装飾
///
/// 既定の余白のままだと、文字を大きくしたときに AppBar の高さ（56dp）を
/// 超えて枠の上下が切れるため、縦の余白を詰める。
InputDecoration searchFieldDecoration({
  required String hintText,
  required bool isDark,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    hintText: hintText,
    hintMaxLines: 1,
    hintStyle: TextStyle(color: isDark ? Colors.white70 : Colors.grey[600]),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    constraints: const BoxConstraints(minHeight: 48),
    suffixIcon: suffixIcon,
  );
}
