import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:worldtime/features/clock/utils/time_table_utils.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/core/theme/app_theme.dart';

/// 時差早見表の表示専用Widget（汎用的な表示Widget）
class TimeTableDailyWidget extends StatelessWidget {
  final String? title;
  final List<String> rowLabels;
  final List<List<Cell>> cells;
  final double firstColumnMaxWidth;

  const TimeTableDailyWidget({
    super.key,
    this.title,
    required this.rowLabels,
    required this.cells,
    required this.firstColumnMaxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // セルの幅を計算（最長の文字列に基づく、太字を考慮しない）
    double cellWidth = 40.0;  // デフォルト
    for (final row in cells) {
      for (final cell in row) {
        final textLength = cell.text.length;
        final estimatedWidth = textLength * 8.0 + 18.0;  // 文字幅8px + padding
        if (estimatedWidth > cellWidth) {
          cellWidth = estimatedWidth;
        }
      }
    }
    // 最大値を制限
    cellWidth = cellWidth.clamp(40.0, 100.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              title!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        TextScaleUtils.noScaling(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
              },
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Table(
                defaultColumnWidth: FixedColumnWidth(cellWidth),
                columnWidths: {
                  0: FixedColumnWidth(firstColumnMaxWidth),
                },
                border: TableBorder.all(
                  color: isDark
                      ? AppTheme.timeTableBorderDark
                      : AppTheme.timeTableBorderLight,
                  width: 1,
                ),
                children: [
                  ...List.generate(rowLabels.length, (rowIndex) {
                    return TableRow(
                      children: [
                        _buildLabelCell(
                          context,
                          rowLabels[rowIndex],
                          isDark: isDark,
                        ),
                        ...cells[rowIndex].map((cellData) {
                          return _buildCell(
                            context,
                            cellData.text,
                            isTransition: cellData.isTransition,
                            isDaytime: cellData.isDaytime,
                            isNighttime: cellData.isNighttime,
                            isDark: isDark,
                          );
                        }),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 1列目のラベルセル
  Widget _buildLabelCell(
      BuildContext context,
      String text, {
        required bool isDark,
      }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.timeTableLabelBgDark
            : AppTheme.timeTableLabelBgLight,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.left,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    );
  }

  /// データセル（2列目以降）
  Widget _buildCell(
      BuildContext context,
      String text, {
        required bool isTransition,
        required bool isDaytime,
        required bool isNighttime,
        required bool isDark,
      }) {
    // 背景色の決定（優先順位: 深夜 > 営業時間）
    Color? backgroundColor;
    if (isNighttime) {
      backgroundColor = isDark
          ? AppTheme.timeTableNighttimeBgDark
          : AppTheme.timeTableNighttimeBgLight;
    } else if (isDaytime) {
      backgroundColor = isDark
          ? AppTheme.timeTableDaytimeBgDark
          : AppTheme.timeTableDaytimeBgLight;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: isTransition
            ? Border(
          left: BorderSide(
            color: isDark
                ? AppTheme.timeTableTransitionDark
                : AppTheme.timeTableTransitionLight,
            width: 3,
          ),
        )
            : null,
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isTransition
                ? (isDark
                ? AppTheme.timeTableTransitionDark
                : AppTheme.timeTableTransitionLight)
                : null,
          ),
          textAlign: TextAlign.right,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    );
  }
}