// lib/widgets/alarm_detail_widget.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/alarm.dart';

class AlarmDetailWidget extends StatelessWidget {
  final Alarm alarm;

  const AlarmDetailWidget({
    super.key,
    required this.alarm,
  });

  /// タイムゾーン情報をテキストで取得（アラーム用）
  String _formatTimezoneForAlarm(tz.TimeZone timeZone) {
    final offset = timeZone.offset;
    final hours = offset ~/ Duration.millisecondsPerHour;
    final minutes = (offset.abs() % Duration.millisecondsPerHour) ~/ Duration.millisecondsPerMinute;

    final sign = hours >= 0 ? '+' : '';
    final minutesPart = minutes > 0 ? ':${minutes.toString().padLeft(2, '0')}' : '';
    final abbreviation = timeZone.abbreviation;

    return 'UTC$sign$hours$minutesPart${abbreviation.isNotEmpty ? ' ($abbreviation)' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy/MM/dd (E) HH:mm', 'ja');
    final triggerTime = DateTime.fromMillisecondsSinceEpoch(alarm.triggerTimeMillis);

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
                    alarm.isPast ? Icons.alarm_off : Icons.alarm,
                    color: alarm.enabled && !alarm.isPast
                        ? Colors.blue
                        : Colors.grey,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alarm.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          dateFormat.format(triggerTime),
                          style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ステータス
              if (!alarm.isPast)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: alarm.enabled ? Colors.blue.shade50 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        alarm.enabled ? Icons.notifications_active : Icons.notifications_off,
                        color: alarm.enabled ? Colors.blue : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          alarm.enabled
                              ? '${alarm.remainingTimeText}にアラームが鳴ります'
                              : 'アラームは無効です',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: alarm.enabled ? Colors.blue : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (alarm.isPast)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.alarm_off, color: Colors.red),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'このアラームは期限切れです',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // 各都市の時刻
              Text(
                '各都市の時刻',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: alarm.locations.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final location = alarm.locations[index];
                  final tzLocation = tz.getLocation(location.timezone);
                  final tzTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
                    tzLocation,
                    alarm.triggerTimeMillis,
                  );

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      location.name,
                      style: TextStyle(
                        fontWeight: index == 0 ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      _formatTimezoneForAlarm(tzLocation.timeZone(alarm.triggerTimeMillis)),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          DateFormat('HH:mm').format(tzTime),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          DateFormat('MM/dd (E)', 'ja').format(tzTime),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // 閉じるボタン
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('閉じる'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}