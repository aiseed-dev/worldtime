// lib/widgets/time_converter_widget.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/shared/widgets/adaptive_controls.dart';
import 'package:worldtime/shared/widgets/timezone_label.dart';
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

    final picked = await pickDate(context, initial: tzTime, withTime: true);
    if (picked == null || !mounted) return;

    // 選択された時刻をそのタイムゾーンで作成
    final selectedTime = tz.TZDateTime(
      tzLocation,
      picked.year,
      picked.month,
      picked.day,
      picked.hour,
      picked.minute,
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

    // 開く前にフォーカスを外す。外さないと、閉じたときにフォーカスが
    // 元の入力欄（リマインダー名など）へ戻り、キーボードがまた出てしまう
    FocusManager.instance.primaryFocus?.unfocus();

    // コントローラはダイアログ側で持ち、閉じるアニメーションの後に破棄する
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _EditTimeDialog(initialText: currentTimeString),
    );

    if (result == null || !mounted) return;

    try {
      // 入力された文字列をパース（日本語キーボードの全角入力も受け付ける）
      final parsedTime = parseEditedTime(result);
      if (parsedTime == null) throw const FormatException();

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
                      final zone = getTimezoneDisplayInfo(
                        widget.timezones[index],
                        _millisecondFromEpoch,
                      );
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          name,
                          style: TextStyle(
                            fontWeight: index == 0
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                          // 長い都市名は 2 行まで折り返す
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: TimezoneLabel(
                          text: zone.utcOffsetText,
                          kind: zone.kind,
                          fontSize: 12,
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
                                        DateFormat(
                                          'yyyy/MM/dd (E)',
                                          'ja',
                                        ).format(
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
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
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

/// 時刻を文字列で編集するダイアログ（入力欄のコントローラを所有する）
class _EditTimeDialog extends StatefulWidget {
  final String initialText;

  const _EditTimeDialog({required this.initialText});

  @override
  State<_EditTimeDialog> createState() => _EditTimeDialogState();
}

class _EditTimeDialogState extends State<_EditTimeDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      return CupertinoAlertDialog(
        title: const Text('時刻を編集'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: _controller,
            placeholder: '例: 2025-10-15 14:30',
            keyboardType: TextInputType.datetime,
            autofocus: true,
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, _controller.text),
            child: const Text('OK'),
          ),
        ],
      );
    }
    return AlertDialog(
      title: const Text('時刻を編集'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: '例: 2025-10-15 14:30',
          border: OutlineInputBorder(),
        ),
        keyboardType: TextInputType.datetime,
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

/// 時刻編集ダイアログの入力を読む。
///
/// 日本語キーボードでは数字や記号が全角になり、空白が抜けることもあるので、
/// 半角にそろえてから `yyyy-MM-dd HH:mm`（`/` 区切りも可）として読む。
/// 読めない時や、ありえない日付・時刻の時は null を返す。
@visibleForTesting
DateTime? parseEditedTime(String input) {
  final normalized = String.fromCharCodes(
    input.runes.map((r) {
      if (r >= 0xFF01 && r <= 0xFF5E) return r - 0xFEE0; // 全角英数記号
      if (r == 0x3000) return 0x20; // 全角空白
      if (r == 0x30FC || r == 0x2212 || r == 0x2010 || r == 0x2013) {
        return 0x2D; // ー − ‐ – をハイフンに
      }
      return r;
    }),
  ).trim();
  final m = RegExp(
    r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})\s*(\d{1,2}):(\d{2})$',
  ).firstMatch(normalized);
  if (m == null) return null;
  final v = [for (var i = 1; i <= 5; i++) int.parse(m.group(i)!)];
  final dt = DateTime(v[0], v[1], v[2], v[3], v[4]);
  // DateTime は 2月30日などを繰り越すので、元の値と一致するか確かめる
  if (dt.year != v[0] ||
      dt.month != v[1] ||
      dt.day != v[2] ||
      dt.hour != v[3] ||
      dt.minute != v[4]) {
    return null;
  }
  return dt;
}
