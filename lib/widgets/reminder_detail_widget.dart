// lib/widgets/reminder_detail_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/reminder.dart';
import '../services/reminder_service.dart';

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
    final offset = timeZone.offset;
    final hours = offset ~/ Duration.millisecondsPerHour;
    final minutes = (offset.abs() % Duration.millisecondsPerHour) ~/ Duration.millisecondsPerMinute;

    final sign = hours >= 0 ? '+' : '';
    final minutesPart = minutes > 0 ? ':${minutes.toString().padLeft(2, '0')}' : '';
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
      return '${weeks}週間前';
    } else if (days > 0) {
      return '${days}日前';
    } else if (hours > 0) {
      return '${hours}時間前';
    } else {
      return '${minutes}分前';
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

    for (final loc in reminder.locations) {
      try {
        final tzLocation = tz.getLocation(loc.timezone);
        final time = tz.TZDateTime.fromMillisecondsSinceEpoch(
          tzLocation,
          reminder.eventTimeMillis,
        );
        buffer.writeln('${loc.name}: ${DateFormat('yyyy/MM/dd HH:mm').format(time)}');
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
      const SnackBar(
        content: Text('コピーしました'),
        duration: Duration(seconds: 2),
      ),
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
            child: const Text(
              '削除',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ReminderService.instance.deleteReminder(reminder.eventTimeMillis);
        if (context.mounted) {
          Navigator.pop(context); // 詳細画面を閉じる
          if (onDelete != null) {
            onDelete!();
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('削除に失敗しました: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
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
                        : (isDark ? Colors.blue.shade300 : Colors.blue.shade700),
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

              // 通知設定
              if (reminder.notifyBeforeMillis.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(
                      Icons.notifications_outlined,
                      size: 20,
                      color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: reminder.notifyBeforeMillis.map((millis) {
                          return Chip(
                            label: Text(_formatNotifyBefore(millis)),
                            visualDensity: VisualDensity.compact,
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              const Divider(),
              const SizedBox(height: 16),

              // 各都市の時刻（タイトルなし）
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reminder.locations.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final location = reminder.locations[index];
                  final tzLocation = tz.getLocation(location.timezone);
                  final tzTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
                    tzLocation,
                    reminder.eventTimeMillis,
                  );
                  final isFirst = index == 0;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      location.name,
                      style: TextStyle(
                        fontWeight: isFirst ? FontWeight.bold : FontWeight.w500,
                        color: isFirst
                            ? (isDark ? Colors.blue.shade300 : Colors.blue.shade700)
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      _formatTimezoneForReminder(tzLocation.timeZone(reminder.eventTimeMillis)),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // 日付と時刻を同じ扱い
                        Text(
                          DateFormat('yyyy/MM/dd (E)', 'ja').format(tzTime),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isFirst ? FontWeight.bold : FontWeight.w500,
                            color: isFirst
                                ? (isDark ? Colors.blue.shade300 : Colors.blue.shade700)
                                : null,
                          ),
                        ),
                        Text(
                          DateFormat('HH:mm').format(tzTime),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isFirst ? FontWeight.bold : FontWeight.w500,
                            color: isFirst
                                ? (isDark ? Colors.blue.shade300 : Colors.blue.shade700)
                                : null,
                          ),
                        ),
                      ],
                    ),
                  );
                },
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