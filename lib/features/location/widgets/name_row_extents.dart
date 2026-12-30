import 'package:flutter/material.dart';

/// 都市名・国名の一覧で、名前の折り返しに合わせた行の高さを求める
///
/// 一覧は五十音バーから移動するため、各行の高さが先に分かっている必要がある。
/// 高さを固定すると、長い名前が折り返したときに次の行へはみ出すので、
/// 折り返しで増える分だけ [baseExtent] に足す。
class NameRowExtents {
  NameRowExtents({required this.baseExtent});

  /// 名前が 1 行のときの行の高さ
  final double baseExtent;

  // 測った結果。幅・文字サイズ・書体が変わったら捨てる
  final Map<(String, bool), double> _extraHeights = {};
  (double, double, TextStyle, TextStyle?, Locale?, bool)? _measuredFor;

  /// [rows] の各行の高さ。secondary を折り返さない一覧では
  /// [secondaryStyle] を省略する。
  ///
  /// [locale] と [boldText] は画面の Text と同じ値を渡す。違うと使われる書体や
  /// 太さが変わり、折り返しの位置が表示とずれる
  List<double> compute({
    required List<({String title, String secondary})> rows,
    required double width,
    required double textScale,
    required TextStyle titleStyle,
    TextStyle? secondaryStyle,
    Locale? locale,
    bool boldText = false,
  }) {
    final key = (
      width,
      textScale,
      titleStyle,
      secondaryStyle,
      locale,
      boldText,
    );
    if (key != _measuredFor) {
      _extraHeights.clear();
      _measuredFor = key;
    }

    double extra(String text, TextStyle style, bool isTitle) =>
        _extraHeights[(text, isTitle)] ??= _wrappedExtraHeight(
          text,
          boldText ? style.copyWith(fontWeight: FontWeight.bold) : style,
          width,
          textScale,
          locale,
        );

    return [
      for (final row in rows)
        baseExtent +
            extra(row.title, titleStyle, true) +
            (secondaryStyle == null
                ? 0
                : extra(row.secondary, secondaryStyle, false)),
    ];
  }

  static double _wrappedExtraHeight(
    String text,
    TextStyle style,
    double width,
    double textScale,
    Locale? locale,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.linear(textScale),
      locale: locale,
    )..layout(maxWidth: width > 0 ? width : 0);
    final lines = painter.computeLineMetrics();
    final extra = lines.length <= 1 ? 0.0 : painter.height - lines.first.height;
    painter.dispose();
    return extra;
  }
}
