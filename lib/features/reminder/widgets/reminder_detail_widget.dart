// lib/widgets/reminder_detail_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/features/reminder/models/reminder.dart';
import 'package:worldtime/features/reminder/services/reminder_service.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';

class ReminderDetailWidget extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ReminderDetailWidget({
    super.key,
    required this.reminder,
    this.onEdit,
    this.onDelete,
  });

  /// タイムゾーン情報をテキストで取得（リマインダー用）
  String _formatTimezoneForReminder(tz.TimeZone timeZone) {
    final offset = timeZone.offset.inMilliseconds;
    final hours = offset ~/ Duration.millisecondsPerHour;
    final minutes =
        (offset.abs() % Duration.millisecondsPerHour) ~/
        Duration.millisecondsPerMinute;

    final sign = hours >= 0 ? '+' : '';
    final minutesPart = minutes > 0
        ? ':${minutes.toString().padLeft(2, '0')}'
        : '';
    final abbreviation = timeZone.abbreviation;

    return 'UTC$sign$hours$minutesPart${abbreviation.isNotEmpty ? ' ($abbreviation)' : ''}';
  }

  /// 通知タイミングを人間が読める形式に変換
  String _formatNotifyBefore(int millis) {
    final minutes = millis ~/ (60 * 1000);
    final hours = minutes ~/ 60;
    final days = hours ~/ 24;
    final weeks = days ~/ 7;

    if (weeks > 0) {
      return '$weeks週間前';
    } else if (days > 0) {
      return '$days日前';
    } else if (hours > 0) {
      return '$hours時間前';
    } else {
      return '$minutes分前';
    }
  }

  /// テキスト形式でフォーマット
  String _formatReminderText(Reminder reminder) {
    final buffer = StringBuffer();
    buffer.writeln(reminder.name);

    if (reminder.memo != null && reminder.memo!.isNotEmpty) {
      buffer.writeln(reminder.memo);
    }
    buffer.writeln();

    for (int i = 0; i < reminder.timezones.length; i++) {
      try {
        final tzLocation = tz.getLocation(reminder.timezones[i]);
        final time = tz.TZDateTime.fromMillisecondsSinceEpoch(
          tzLocation,
          reminder.eventTimeMillis,
        );
        final nameJa = reminder.locationNamesJa[i];
        final nameEn = reminder.locationNamesEn[i];
        buffer.writeln(
          '$nameJa ($nameEn): ${DateFormat('yyyy/MM/dd HH:mm').format(time)}',
        );
      } catch (e) {
        // エラーは無視
      }
    }

    return buffer.toString();
  }

  /// クリップボードにコピー
  void _copyToClipboard(BuildContext context) {
    final text = _formatReminderText(reminder);
    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('コピーしました'), duration: Duration(seconds: 2)),
    );
  }

  /// 編集画面を開く
  void _editReminder(BuildContext context) {
    Navigator.pop(context); // 詳細画面を閉じる
    if (onEdit != null) {
      onEdit!();
    }
  }

  /// 削除確認
  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('削除確認'),
        content: Text('「${reminder.name}」を削除しますか?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('削除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && reminder.id != null) {
      try {
        await ReminderService.instance.deleteReminder(reminder.id!);
        if (context.mounted) {
          Navigator.pop(context);
          if (onDelete != null) {
            onDelete!();
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('削除に失敗しました: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ヘッダー
              Row(
                children: [
                  Icon(
                    reminder.isPast ? Icons.event_busy : Icons.event_available,
                    color: reminder.isPast
                        ? (isDark ? Colors.grey.shade500 : Colors.grey.shade600)
                        : (isDark
                              ? Colors.blue.shade300
                              : Colors.blue.shade700),
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      reminder.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // メモ（タイトルなし、枠なし、あればそのまま表示）
              if (reminder.memo != null && reminder.memo!.isNotEmpty) ...[
                Text(
                  reminder.memo!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
              ],

              // 通知設定・状態
              Row(
                children: [
                  Icon(
                    reminder.isPast
                        ? Icons.event_busy
                        : (reminder.hasNotification
                              ? Icons.notifications_outlined
                              : Icons.notifications_off_outlined),
                    size: 20,
                    color: reminder.isPast
                        ? Colors.grey
                        : (reminder.hasNotification
                              ? (isDark
                                    ? Colors.blue.shade300
                                    : Colors.blue.shade700)
                              : Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // イベント経過表示（経過後は他の通知情報は非表示）
                        if (reminder.isPast)
                          Chip(
                            label: Text(
                              'イベント経過',
                              style: TextStyle(
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                              ),
                            ),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade200,
                            side: BorderSide.none,
                          )
                        // 通知設定（イベント経過前のみ）
                        else if (reminder.hasNotification) ...[
                          if (reminder.notifyOnEvent)
                            const Chip(
                              label: Text('イベント時刻'),
                              visualDensity: VisualDensity.compact,
                            ),
                          if (reminder.notifyBeforeMillis != null &&
                              reminder.notifyBeforeMillis! > 0)
                            Chip(
                              label: Text(
                                _formatNotifyBefore(
                                  reminder.notifyBeforeMillis!,
                                ),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          if (reminder.notifyBeforeMillis2 != null)
                            Chip(
                              label: Text(
                                _formatNotifyBefore(
                                  reminder.notifyBeforeMillis2!,
                                ),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                        ] else
                          Chip(
                            label: Text(
                              '通知なし',
                              style: TextStyle(
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                              ),
                            ),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade200,
                            side: BorderSide.none,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // 各都市の時刻（タイトルなし）
              TextScaleUtils.clampedScaling(
                maxScaleFactor: 1.3,
                child: Column(
                  children: List.generate(reminder.timezones.length, (index) {
                    final timezone = reminder.timezones[index];
                    final nameJa = reminder.locationNamesJa[index];
                    final nameEn = reminder.locationNamesEn[index];

                    // 保存されたタイムゾーンIDがtzデータベースに無い場合に備える
                    final tz.Location tzLocation;
                    try {
                      tzLocation = tz.getLocation(timezone);
                    } catch (e) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (index > 0) const Divider(height: 16),
                          Text(nameJa, style: const TextStyle(fontSize: 16)),
                          Text(
                            '$nameEn  ($timezone: 不明なタイムゾーン)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      );
                    }
                    final tzTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
                      tzLocation,
                      reminder.eventTimeMillis,
                    );
                    final isFirst = index == 0;
                    final tzInfo = _formatTimezoneForReminder(
                      tzLocation.timeZone(reminder.eventTimeMillis),
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (index > 0) const Divider(height: 16),
                        // 地点名行
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 左側：地点名
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nameJa,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isFirst
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                      color: isFirst
                                          ? (isDark
                                                ? Colors.blue.shade300
                                                : Colors.blue.shade700)
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$nameEn  $tzInfo',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // 右側：日時
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  DateFormat(
                                    'yyyy/MM/dd (E)',
                                    'ja',
                                  ).format(tzTime),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isFirst
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isFirst
                                        ? (isDark
                                              ? Colors.blue.shade300
                                              : Colors.blue.shade700)
                                        : null,
                                  ),
                                ),
                                Text(
                                  DateFormat('HH:mm').format(tzTime),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isFirst
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isFirst
                                        ? (isDark
                                              ? Colors.blue.shade300
                                              : Colors.blue.shade700)
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    );
                  }),
                ),
              ),
              const SizedBox(height: 24),

              // 操作ボタン
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copyToClipboard(context),
                      icon: const Icon(Icons.copy),
                      label: const Text('コピー'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _editReminder(context),
                      icon: const Icon(Icons.edit),
                      label: const Text('編集'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmDelete(context),
                      icon: const Icon(Icons.delete),
                      label: const Text('削除'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
