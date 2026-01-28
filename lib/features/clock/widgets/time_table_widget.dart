import 'package:flutter/material.dart';
import 'time_table_daily_widget.dart';
import 'package:worldtime/features/clock/utils/time_table_utils.dart';

/// 時差早見表のデータ準備と表示を行う親Widget
class TimeTableWidget extends StatelessWidget {
  final List<String> names;      // 地域名のリスト
  final List<String> timezones;  // タイムゾーンのリスト

  const TimeTableWidget({
    super.key,
    required this.names,
    required this.timezones,
  });

  @override
  Widget build(BuildContext context) {
    if (timezones.length < 2 || names.length != timezones.length) {
      return const SizedBox.shrink();
    }

    final rowLabels = names;
    final firstColumnMaxWidth = 80.0;
    final result = prepareTableData(timezones);
    final titles = result['titles'] as List<String>;
    final allCells = result['cells'] as List<List<List<Cell>>>;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // タイトル
            Text(
              '時差早見表',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // 各日の表を順番に表示
            ...List.generate(titles.length, (i) {
              return Column(
                children: [
                  if (i > 0) const SizedBox(height: 32),  // 表の間隔
                  TimeTableDailyWidget(
                    title: titles[i],
                    rowLabels: rowLabels,
                    cells: allCells[i],
                    firstColumnMaxWidth: firstColumnMaxWidth,
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}