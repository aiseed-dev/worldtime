// lib/widgets/alarm_form_widget.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/alarm.dart';
import '../services/alarm_service.dart';
import '../services/favorite_service.dart';

class AlarmFormWidget extends StatefulWidget {
  final Alarm? alarm; // 編集時は既存のアラームを渡す

  const AlarmFormWidget({super.key, this.alarm});

  @override
  State<AlarmFormWidget> createState() => _AlarmFormWidgetState();
}

class _AlarmFormWidgetState extends State<AlarmFormWidget> {
  final AlarmService _alarmService = AlarmService.instance;
  final FavoriteService _favoriteService = FavoriteService.instance;

  late TextEditingController _nameController;
  late DateTime _selectedDateTime;
  late String _selectedTimezone;

  @override
  void initState() {
    super.initState();

    // 既存のアラームがあれば編集モード
    if (widget.alarm != null) {
      _nameController = TextEditingController(text: widget.alarm!.name);
      _selectedDateTime = DateTime.fromMillisecondsSinceEpoch(
        widget.alarm!.triggerTimeMillis,
      );
      // 最初のお気に入りのタイムゾーンを使用
      _selectedTimezone = widget.alarm!.locations.isNotEmpty
          ? widget.alarm!.locations[0].timezone
          : 'Asia/Tokyo';
    } else {
      _nameController = TextEditingController();
      _selectedDateTime = DateTime.now().add(const Duration(hours: 1));
      // 現在の最初のお気に入りのタイムゾーンを使用
      final favorites = _favoriteService.favorites;
      _selectedTimezone = favorites.isNotEmpty
          ? favorites[0].timezone
          : 'Asia/Tokyo';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// 日付を選択
  Future<void> _selectDate() async {
    final tzLocation = tz.getLocation(_selectedTimezone);
    final tzTime = tz.TZDateTime.from(_selectedDateTime, tzLocation);

    final date = await showDatePicker(
      context: context,
      initialDate: tzTime,
      firstDate: tz.TZDateTime.now(tzLocation),
      lastDate: tz.TZDateTime(tzLocation, 2100),
    );

    if (date != null && mounted) {
      setState(() {
        _selectedDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          _selectedDateTime.hour,
          _selectedDateTime.minute,
        );
      });
    }
  }

  /// 時刻を選択
  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );

    if (time != null && mounted) {
      setState(() {
        _selectedDateTime = DateTime(
          _selectedDateTime.year,
          _selectedDateTime.month,
          _selectedDateTime.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  /// アラームを保存
  void _saveAlarm() {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('アラーム名を入力してください')),
      );
      return;
    }

    // 選択されたタイムゾーンでの時刻を作成
    final tzLocation = tz.getLocation(_selectedTimezone);
    final tzTime = tz.TZDateTime(
      tzLocation,
      _selectedDateTime.year,
      _selectedDateTime.month,
      _selectedDateTime.day,
      _selectedDateTime.hour,
      _selectedDateTime.minute,
    );

    if (widget.alarm != null) {
      // 編集モード
      final updatedAlarm = widget.alarm!.copyWith(
        name: name,
        triggerTimeMillis: tzTime.millisecondsSinceEpoch,
      );
      _alarmService.updateAlarm(updatedAlarm);
    } else {
      // 新規作成モード
      final alarm = _alarmService.createAlarmFromCurrentFavorites(
        name: name,
        triggerTimeMillis: tzTime.millisecondsSinceEpoch,
      );
      _alarmService.addAlarm(alarm);
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _favoriteService.favorites;
    final dateFormat = DateFormat('yyyy/MM/dd (E)', 'ja');
    final timeFormat = DateFormat('HH:mm');

    return Dialog(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // タイトル
              Text(
                widget.alarm != null ? 'アラームを編集' : 'アラームを作成',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // アラーム名
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'アラーム名',
                  hintText: '例: 会議開始',
                  border: OutlineInputBorder(),
                ),
                autofocus: widget.alarm == null,
              ),
              const SizedBox(height: 16),

              // タイムゾーン選択
              if (favorites.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _selectedTimezone,
                  decoration: const InputDecoration(
                    labelText: 'タイムゾーン',
                    border: OutlineInputBorder(),
                  ),
                  items: favorites.map((fav) {
                    return DropdownMenuItem(
                      value: fav.timezone,
                      child: Text(fav.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedTimezone = value;
                      });
                    }
                  },
                ),
              const SizedBox(height: 16),

              // 日付選択
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: '日付',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    dateFormat.format(_selectedDateTime),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 時刻選択
              InkWell(
                onTap: _selectTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: '時刻',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.access_time),
                  ),
                  child: Text(
                    timeFormat.format(_selectedDateTime),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // プレビュー
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'プレビュー',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _buildPreviewText(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ボタン
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('キャンセル'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveAlarm,
                    child: Text(widget.alarm != null ? '更新' : '作成'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildPreviewText() {
    final tzLocation = tz.getLocation(_selectedTimezone);
    final tzTime = tz.TZDateTime(
      tzLocation,
      _selectedDateTime.year,
      _selectedDateTime.month,
      _selectedDateTime.day,
      _selectedDateTime.hour,
      _selectedDateTime.minute,
    );

    final now = tz.TZDateTime.now(tzLocation);
    final duration = tzTime.difference(now);

    if (duration.isNegative) {
      return '選択された時刻は過去です';
    }

    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;

    if (days > 0) {
      return '${days}日${hours}時間${minutes}分後にアラームが鳴ります';
    } else if (hours > 0) {
      return '${hours}時間${minutes}分後にアラームが鳴ります';
    } else {
      return '${minutes}分後にアラームが鳴ります';
    }
  }
}