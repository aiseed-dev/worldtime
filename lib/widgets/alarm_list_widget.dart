// lib/widgets/alarm_list_widget.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/alarm.dart';
import '../services/alarm_service.dart';
import 'alarm_form_widget.dart';
import 'alarm_detail_widget.dart';

class AlarmListWidget extends StatefulWidget {
  const AlarmListWidget({super.key});

  @override
  State<AlarmListWidget> createState() => _AlarmListWidgetState();
}

class _AlarmListWidgetState extends State<AlarmListWidget> {
  final AlarmService _alarmService = AlarmService.instance;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  Future<void> _initializeService() async {
    await _alarmService.initialize();
    if (mounted) {
      setState(() {});
    }
  }

  /// アラーム作成画面を表示
  Future<void> _showCreateAlarmDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const AlarmFormWidget(),
    );

    if (result == true && mounted) {
      setState(() {});
    }
  }

  /// アラーム編集画面を表示
  Future<void> _showEditAlarmDialog(Alarm alarm) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlarmFormWidget(alarm: alarm),
    );

    if (result == true && mounted) {
      setState(() {});
    }
  }

  /// アラーム詳細を表示
  void _showAlarmDetail(Alarm alarm) {
    showDialog(
      context: context,
      builder: (context) => AlarmDetailWidget(alarm: alarm),
    );
  }

  /// アラーム削除確認
  Future<void> _confirmDelete(Alarm alarm) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('アラームを削除'),
        content: Text('「${alarm.name}」を削除しますか?'),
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
      _alarmService.deleteAlarm(alarm.id);
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final alarms = _alarmService.alarms;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ヘッダー
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'アラーム',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _showCreateAlarmDialog,
                  tooltip: 'アラームを追加',
                ),
              ],
            ),
          ),

          // アラームリスト
          if (alarms.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'アラームがありません\n右上の「+」ボタンから追加できます',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: alarms.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final alarm = alarms[index];
                return _buildAlarmTile(alarm);
              },
            ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildAlarmTile(Alarm alarm) {
    final triggerTime = DateTime.fromMillisecondsSinceEpoch(alarm.triggerTimeMillis);
    final dateFormat = DateFormat('yyyy/MM/dd HH:mm');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: Icon(
        alarm.isPast ? Icons.alarm_off : Icons.alarm,
        color: alarm.enabled && !alarm.isPast ? Colors.blue : Colors.grey,
        size: 32,
      ),
      title: Text(
        alarm.name,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: alarm.enabled ? null : Colors.grey,
          decoration: alarm.isPast ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateFormat.format(triggerTime),
            style: TextStyle(
              color: alarm.enabled ? null : Colors.grey,
            ),
          ),
          if (!alarm.isPast)
            Text(
              alarm.remainingTimeText,
              style: TextStyle(
                fontSize: 12,
                color: alarm.enabled ? Colors.blue : Colors.grey,
              ),
            ),
          if (alarm.isPast)
            const Text(
              '期限切れ',
              style: TextStyle(
                fontSize: 12,
                color: Colors.red,
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 詳細ボタン
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showAlarmDetail(alarm),
            tooltip: '詳細',
          ),
          // 有効/無効スイッチ
          if (!alarm.isPast)
            Switch(
              value: alarm.enabled,
              onChanged: (value) {
                _alarmService.toggleAlarm(alarm.id);
                setState(() {});
              },
            ),
          // メニュー
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  _showEditAlarmDialog(alarm);
                  break;
                case 'delete':
                  _confirmDelete(alarm);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 20),
                    SizedBox(width: 8),
                    Text('編集'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('削除', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      onTap: () => _showAlarmDetail(alarm),
    );
  }
}