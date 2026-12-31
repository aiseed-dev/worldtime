import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/services.dart';
import 'package:worldtime/core/services/timezone_database.dart';
import 'package:worldtime/core/theme/app_theme.dart';
import 'package:worldtime/features/clock/screens/timezone_history_screen.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';
import 'package:worldtime/shared/widgets/timezone_label.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';

/// サマータイム&タイムゾーン情報表示
class DstScheduleWidget extends StatelessWidget {
  final String timezone;

  const DstScheduleWidget({super.key, required this.timezone});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    try {
      final location = tz.getLocation(timezone);
      final now = DateTime.now().millisecondsSinceEpoch;
      final current = location.lookupTimeZone(now);

      final oneYearAgo = now - 365 * 24 * 60 * 60 * 1000;
      final threeYearsLater = now + 3 * 365 * 24 * 60 * 60 * 1000;

      // 現在のタイムゾーンのstartが1年以上前、endが3年以上先の場合
      if (current.start < oneYearAgo && current.end > threeYearsLater) {
        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 16),
                Text(
                  current.timeZone.isDst
                      ? 'サマータイムを実施しています。'
                      : 'サマータイムを実施していません。',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                _buildHistoryButton(context),
              ],
            ),
          ),
        );
      }

      // それ以外の場合は、リスト形式で表示
      final timezones = getTimezoneTransitions(timezone);

      if (timezones.isEmpty) {
        return const SizedBox.shrink();
      }

      return Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: timezones.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final tzData = timezones[index];
                  final start = tzData['start'] as int;
                  final end = tzData['end'] as int;

                  // 現在時刻がこのタイムゾーンに含まれるかチェック
                  final isCurrent = start <= now && now < end;

                  return _buildTimezoneItem(
                    tzData,
                    location,
                    context,
                    isDark,
                    isCurrent,
                  );
                },
              ),
              _buildHistoryButton(context),
            ],
          ),
        ),
      );
    } catch (e) {
      return const SizedBox.shrink();
    }
  }

  /// 見出しと、データの出どころ（tzdata の版）
  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final version = TimezoneDatabase.version;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextScaleUtils.clampedScaling(
            maxScaleFactor: 1.3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'サマータイム&タイムゾーン',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  version == null ? 'タイムゾーンデータ' : 'タイムゾーンデータ $version',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy),
          tooltip: '過去から$tzDataLastYear年までの切り替えを、表の形式（TSV）でコピー',
          onPressed: () => _copyAllDataToClipboard(context),
        ),
      ],
    );
  }

  /// 変更の歴史の画面を開く
  Widget _buildHistoryButton(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    // カード全体が 1 つのボタンとして読み上げられないように分ける
    child: Semantics(
      container: true,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          Icons.history,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text('変更の歴史'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => TimezoneHistoryScreen(timezone: timezone),
          ),
        ),
      ),
    ),
  );

  /// 全データをTSV形式でクリップボードにコピー
  Future<void> _copyAllDataToClipboard(BuildContext context) async {
    try {
      // 全データを取得（tzDataLastYear年まで）
      final tsvData = getAllTimezoneTransitionsAsTsv(timezone);

      // クリップボードにコピー
      await Clipboard.setData(ClipboardData(text: tsvData));

      // データ行数をカウント（ヘッダー行の分を除く）
      final lineCount = '\n'.allMatches(tsvData).length - 1;

      // 成功メッセージを表示
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$lineCount件のデータをコピーしました（$tzDataLastYear年まで）'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      // エラーメッセージを表示
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('コピーに失敗しました'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// タイムゾーン項目を構築（3列表示）
  Widget _buildTimezoneItem(
    Map<String, dynamic> tzData,
    tz.Location location,
    BuildContext context,
    bool isDark,
    bool isCurrent,
  ) {
    final instant = tzData['instant'] as tz.TzInstant;
    final start = tzData['start'] as int?;
    final end = tzData['end'] as int?;

    if (start == null) return const SizedBox.shrink();

    final startTime = tz.TZDateTime.fromMillisecondsSinceEpoch(location, start);
    final endTime = end != null
        ? tz.TZDateTime.fromMillisecondsSinceEpoch(location, end - 1000)
        : null;

    final startStr = _formatDateTime(startTime);
    final endStr = endTime != null ? _formatDateTime(endTime) : '∞';

    final abbr = instant.timeZone.abbreviation;
    final offset = _formatOffset(instant.timeZone.offset.inMilliseconds);
    final isDst = instant.timeZone.isDst;
    // ほかの画面の時間帯と同じ色にする。ここには言葉も添えて、色の意味がわかるようにする
    final zoneStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: TimezoneLabel.colorOf(
        getTimezoneDisplayInfo(timezone, start).kind,
        onDark: isDark,
      ),
    );

    return Container(
      color: isCurrent
          ? (isDark ? AppTheme.currentRowDark : AppTheme.currentRowLight)
          : null,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: TextScaleUtils.clampedScaling(
          maxScaleFactor: 1.0,
          child: Row(
            children: [
              // 第1列：期間
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      startStr,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      endStr,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // 第2列：タイムゾーン情報 + 夏時間
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1行目: 略称 + 夏時間
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            abbr,
                            style: zoneStyle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isDst)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text('夏時間', style: zoneStyle),
                          ),
                      ],
                    ),
                    // 2行目: UTCオフセット
                    Text(
                      'UTC$offset',
                      style: zoneStyle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 日時をフォーマット（yyyy-MM-dd (E) HH:mm:ss）
  String _formatDateTime(tz.TZDateTime dateTime) {
    final datePart = DateFormat('yyyy-MM-dd').format(dateTime);
    final weekday = DateFormat('E', 'ja').format(dateTime);
    final timePart = DateFormat('HH:mm:ss').format(dateTime);

    return '$datePart ($weekday) $timePart';
  }

  /// オフセットをフォーマット（+09:00形式）
  String _formatOffset(int milliseconds) {
    final minutes = milliseconds ~/ (60 * 1000);
    final hours = minutes ~/ 60;
    final mins = minutes.abs() % 60;

    final sign = minutes >= 0 ? '+' : '-';
    if (mins == 0) {
      return '$sign${hours.abs().toString().padLeft(2, '0')}:00';
    }
    return '$sign${hours.abs().toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
  }
}
