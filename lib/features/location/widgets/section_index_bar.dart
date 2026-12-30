import 'package:flutter/material.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';

const double _kFontSize = 11;
const double _kVerticalPadding = 8;

/// 間引いて表示するときの、見出し同士の最小の間隔
const double _kMinLabelSpacing = 14;

/// 五十音の各行の先頭。間引くときはこれを残す
const Set<String> _kanaRowHeads = {
  'ア',
  'カ',
  'サ',
  'タ',
  'ナ',
  'ハ',
  'マ',
  'ヤ',
  'ラ',
  'ワ',
  '漢字',
};

/// 高さ [height] に文字をつぶさず表示できる見出しの番号を返す
///
/// 全部入るなら全部。入らないときは、五十音なら各行の先頭（ア・カ・サ…）、
/// それ以外は等間隔に、重ならない分だけを残す。
@visibleForTesting
Set<int> visibleSectionIndexes(List<String> sections, double height) {
  if (sections.isEmpty || height <= 0) return const {};
  final rowHeight = height / sections.length;
  if (rowHeight >= _kFontSize) {
    return {for (var i = 0; i < sections.length; i++) i};
  }

  final isKana = sections.contains('ア');
  final visible = <int>{};
  double? lastPosition;
  for (var i = 0; i < sections.length; i++) {
    if (isKana && !_kanaRowHeads.contains(sections[i])) continue;
    final position = i * rowHeight;
    if (lastPosition != null && position - lastPosition < _kMinLabelSpacing) {
      continue;
    }
    visible.add(i);
    lastPosition = position;
  }
  return visible;
}

/// 一覧の右端に出す見出しバー（タップ・ドラッグで移動）
///
/// キーボードが出るなどして高さが足りないときは見出しを間引いて表示する。
/// 間引いた見出しも、その位置に触れれば選べる。
class SectionIndexBar extends StatefulWidget {
  final List<String> sections;
  final ValueChanged<String> onSectionTap;

  /// 触れている見出しと、触れているかどうかを親に知らせる
  final void Function(String? section, bool isDragging) onDragUpdate;
  final bool isDark;

  /// バーの幅。一覧の文字が下に入らないように余白を取るときに使う
  static const double width = 40;

  const SectionIndexBar({
    super.key,
    required this.sections,
    required this.onSectionTap,
    required this.onDragUpdate,
    required this.isDark,
  });

  @override
  State<SectionIndexBar> createState() => _SectionIndexBarState();
}

class _SectionIndexBarState extends State<SectionIndexBar> {
  void _select(double dy, double contentHeight) {
    if (contentHeight <= 0) return;
    final rowHeight = contentHeight / widget.sections.length;
    final index = ((dy - _kVerticalPadding) / rowHeight).floor().clamp(
      0,
      widget.sections.length - 1,
    );
    final section = widget.sections[index];
    widget.onSectionTap(section);
    widget.onDragUpdate(section, true);
  }

  void _endDrag() => widget.onDragUpdate(null, false);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentHeight = constraints.maxHeight - _kVerticalPadding * 2;
        final visible = visibleSectionIndexes(widget.sections, contentHeight);
        final style = TextStyle(
          fontSize: _kFontSize,
          height: 1,
          fontWeight: FontWeight.w600,
          color: widget.isDark ? Colors.blue[300] : Colors.blue[700],
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) =>
              _select(details.localPosition.dy, contentHeight),
          onVerticalDragUpdate: (details) =>
              _select(details.localPosition.dy, contentHeight),
          onVerticalDragEnd: (_) => _endDrag(),
          onVerticalDragCancel: _endDrag,
          onTapUp: (_) => _endDrag(),
          child: Container(
            width: SectionIndexBar.width,
            padding: const EdgeInsets.symmetric(
              vertical: _kVerticalPadding,
              horizontal: 4,
            ),
            child: TextScaleUtils.noScaling(
              child: Column(
                children: [
                  for (var i = 0; i < widget.sections.length; i++)
                    Expanded(
                      child: visible.contains(i)
                          // 行の高さが文字より低くても、文字を切らずに出す
                          ? OverflowBox(
                              maxHeight: double.infinity,
                              child: Text(widget.sections[i], style: style),
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
