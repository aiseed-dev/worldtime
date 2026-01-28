// lib/widgets/time_converter_widget.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/shared/utils/timezone_utils.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'infinite_slider_widget.dart';

class TimeConverterWidget extends StatefulWidget {
  final List<String> names; // 地点名リスト
  final List<String> timezones; // タイムゾーンリスト
  final int? initialMillis; // 初期時刻（オプション）
  final Function(int)? onTimeChanged; // 時刻変更のコールバック（アラーム用）
  final String? title;

  const TimeConverterWidget({
    super.key,
    required this.names,
    required this.timezones,
    this.initialMillis,
    this.onTimeChanged,
    this.title,
  }) : assert(
         names.length == timezones.length,
         'names and timezones must have the same length',
       );

  @override
  State<TimeConverterWidget> createState() => _TimeConverterWidgetState();
}

class _TimeConverterWidgetState extends State<TimeConverterWidget> {
  int _millisecondFromEpoch = 0;
  late List<tz.Location> _tzLocations;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    // initialMillisが指定されていればそれを使用、なければ現在時刻
    _millisecondFromEpoch =
        widget.initialMillis ?? DateTime.now().millisecondsSinceEpoch;
    _initializeTimezones();
  }

  void _initializeTimezones() {
    try {
      _tzLocations = widget.timezones.map((t) => tz.getLocation(t)).toList();
      _hasError = false;
    } catch (e) {
      debugPrint('Error initializing timezones: $e');
      _hasError = true;
    }
  }

  /// 時刻を更新し、コールバックを呼ぶ
  void _updateTime(int newMillis) {
    setState(() {
      _millisecondFromEpoch = newMillis;
    });
    // コールバックが設定されていれば呼ぶ（アラーム作成時など）
    widget.onTimeChanged?.call(newMillis);
  }

  /// カレンダーで時刻を選択
  Future<void> _selectTimeForLocation(
    int millisecondFromEpoch,
    tz.Location tzLocation,
  ) async {
    // 指定されたタイムゾーンでの時刻を取得
    final tzTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
      tzLocation,
      millisecondFromEpoch,
    );

    // 日付を選択（テキストスケーリングを制限）
    final date = await showDatePicker(
      context: context,
      initialDate: tzTime,
      firstDate: tz.TZDateTime(tzLocation, 2000),
      lastDate: tz.TZDateTime(tzLocation, 2100),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.of(context).textScaler.scale(1.0).clamp(1.0, 1.3),
            ),
          ),
          child: child!,
        );
      },
    );

    if (date == null || !mounted) return;

    // 時刻を選択（テキストスケーリングを制限）
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(tzTime),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.of(context).textScaler.scale(1.0).clamp(1.0, 1.3),
            ),
          ),
          child: child!,
        );
      },
    );

    if (time == null || !mounted) return;

    // 選択された時刻をそのタイムゾーンで作成
    final selectedTime = tz.TZDateTime(
      tzLocation,
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    _updateTime(selectedTime.millisecondsSinceEpoch);
  }

  /// テキストフィールドから時刻を編集
  Future<void> _editTimeForLocation(
    int millisecondFromEpoch,
    tz.Location tzLocation,
  ) async {
    // 指定されたタイムゾーンでの時刻を取得してフォーマット
    final tzTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
      tzLocation,
      millisecondFromEpoch,
    );
    final currentTimeString = DateFormat('yyyy-MM-dd HH:mm').format(tzTime);

    final controller = TextEditingController(text: currentTimeString);

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('時刻を編集'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '例: 2025-10-15 14:30',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (result == null || !mounted) return;

    try {
      // 入力された文字列をパース
      final parsedTime = DateFormat('yyyy-MM-dd HH:mm').parse(result);

      // そのタイムゾーンで時刻を作成
      final selectedTime = tz.TZDateTime(
        tzLocation,
        parsedTime.year,
        parsedTime.month,
        parsedTime.day,
        parsedTime.hour,
        parsedTime.minute,
      );

      _updateTime(selectedTime.millisecondsSinceEpoch);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('時刻の形式が正しくありません')));
    }
  }

  /// スライダーからのオフセット更新
  void _onOffsetChanged(double offsetPixels) {
    const pixelsPerMinute = 1.0;
    final millisecondFromEpoch =
        _millisecondFromEpoch +
        (offsetPixels / pixelsPerMinute).toInt() * 60 * 1000;
    final roundedMillisecondsFromEpoch =
        millisecondFromEpoch ~/ (5 * 60 * 1000) * (5 * 60 * 1000);
    _updateTime(roundedMillisecondsFromEpoch);
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError || widget.names.isEmpty) {
      return Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Text(_hasError ? 'タイムゾーンの読み込みに失敗しました' : '地点がありません'),
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextScaleUtils.noScaling(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.title != null) ...[
                    Text(
                      widget.title!,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.names.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final name = widget.names[index];
                      final tzLocation = _tzLocations[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          name,
                          style: TextStyle(
                            fontWeight: index == 0
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        subtitle: Text(
                          timezoneText(
                            tzLocation.timeZone(_millisecondFromEpoch),
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () => _editTimeForLocation(
                                _millisecondFromEpoch,
                                tzLocation,
                              ),
                              child: Container(
                                width: 130,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Theme.of(context).dividerColor,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                    // 日付と曜日
                                    Text(
                                      DateFormat('yyyy/MM/dd (E)', 'ja').format(
                                        tz.TZDateTime.fromMillisecondsSinceEpoch(
                                          tzLocation,
                                          _millisecondFromEpoch,
                                        ),
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    // 時刻
                                    Text(
                                      DateFormat('HH:mm').format(
                                        tz.TZDateTime.fromMillisecondsSinceEpoch(
                                          tzLocation,
                                          _millisecondFromEpoch,
                                        ),
                                      ),
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // カレンダーアイコン
                            IconButton(
                              icon: const Icon(Icons.calendar_today, size: 19),
                              onPressed: () => _selectTimeForLocation(
                                _millisecondFromEpoch,
                                tzLocation,
                              ),
                              tooltip: 'カレンダーで選択',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 0,
                                minHeight: 32,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // 無限スライダー（名前変更）
          InfiniteSliderWidget(onOffsetChanged: _onOffsetChanged, height: 60),
        ],
      ),
    );
  }
}
