import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// iPhone・iPad では iOS の部品、それ以外では Material の部品を出す共通関数。
///
/// 分けるのは部品だけ。レイアウトは機種で分けない（ui-design-rules 参照）。
bool isCupertino(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.iOS;

/// 「はい / いいえ」の確認。閉じられたときは false
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'キャンセル',
  bool destructive = false,
}) async {
  final result = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) => isCupertino(context)
        ? CupertinoAlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(context, false),
                child: Text(cancelLabel),
              ),
              CupertinoDialogAction(
                isDefaultAction: !destructive,
                isDestructiveAction: destructive,
                onPressed: () => Navigator.pop(context, true),
                child: Text(confirmLabel),
              ),
            ],
          )
        : AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(cancelLabel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  confirmLabel,
                  style: destructive
                      ? TextStyle(color: Theme.of(context).colorScheme.error)
                      : null,
                ),
              ),
            ],
          ),
  );
  return result ?? false;
}

/// 選択肢の 1 つ
class Choice<T> {
  final T value;
  final String label;
  final String? description;
  final IconData? icon;
  final bool destructive;

  const Choice(
    this.value,
    this.label, {
    this.description,
    this.icon,
    this.destructive = false,
  });
}

/// 選択肢から 1 つ選ぶ。選ばずに閉じたときは null。
///
/// [selected] を渡すと、今の値に印を付ける
Future<T?> showChoices<T extends Object>(
  BuildContext context, {
  String? title,
  String? message,
  required List<Choice<T>> choices,
  T? selected,
}) {
  if (isCupertino(context)) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: title == null ? null : Text(title),
        message: message == null ? null : Text(message),
        actions: [
          for (final choice in choices)
            CupertinoActionSheetAction(
              isDestructiveAction: choice.destructive,
              onPressed: () => Navigator.pop(context, choice.value),
              child: Semantics(
                selected: selected == null ? null : choice.value == selected,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(child: Text(choice.label)),
                    if (choice.value == selected) ...[
                      const SizedBox(width: 8),
                      const Icon(CupertinoIcons.check_mark, size: 18),
                    ],
                  ],
                ),
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
      ),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return SimpleDialog(
        title: title == null ? null : Text(title),
        children: [
          for (final choice in choices)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, choice.value),
              child: Row(
                children: [
                  if (selected != null) ...[
                    Icon(
                      choice.value == selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (choice.icon != null) ...[
                    Icon(choice.icon, size: 24),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(choice.label),
                        if (choice.description != null)
                          Text(
                            choice.description!,
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Text(message, style: theme.textTheme.bodySmall),
            ),
        ],
      );
    },
  );
}

/// 項目ごとの操作メニュー（⋮ / …）
class AdaptiveMenuButton<T extends Object> extends StatelessWidget {
  final List<Choice<T>> choices;
  final ValueChanged<T> onSelected;

  const AdaptiveMenuButton({
    super.key,
    required this.choices,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      return IconButton(
        icon: const Icon(CupertinoIcons.ellipsis_circle),
        tooltip: '操作',
        onPressed: () async {
          final value = await showChoices<T>(context, choices: choices);
          if (value != null && context.mounted) onSelected(value);
        },
      );
    }
    return PopupMenuButton<T>(
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final choice in choices)
          PopupMenuItem(
            value: choice.value,
            child: Row(
              children: [
                if (choice.icon != null) ...[
                  Icon(
                    choice.icon,
                    size: 20,
                    color: choice.destructive
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  choice.label,
                  style: choice.destructive
                      ? TextStyle(color: Theme.of(context).colorScheme.error)
                      : null,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

final DateTime _firstDate = DateTime(2000);
final DateTime _lastDate = DateTime(2100);

/// 日付（[withTime] なら時刻も）を選ぶ。やめたときは null。
///
/// 値は年月日と時分だけを使う。どの地点の時刻かは呼び出し側で決める。
/// 端末の夏時間に左右されないよう、UTC の DateTime に入れて返す。
Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime initial,
  bool withTime = false,
}) async {
  Widget clamp(BuildContext context, Widget? child) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child!);

  if (isCupertino(context)) {
    return showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (context) => clamp(
        context,
        _CupertinoDateSheet(initial: initial, withTime: withTime),
      ),
    );
  }

  final date = await showDatePicker(
    context: context,
    initialDate: DateTime(initial.year, initial.month, initial.day),
    firstDate: _firstDate,
    lastDate: _lastDate,
    builder: clamp,
  );
  if (date == null) return null;
  if (!withTime) return DateTime.utc(date.year, date.month, date.day);
  if (!context.mounted) return null;

  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    builder: clamp,
  );
  if (time == null) return null;
  return DateTime.utc(date.year, date.month, date.day, time.hour, time.minute);
}

class _CupertinoDateSheet extends StatefulWidget {
  final DateTime initial;
  final bool withTime;

  const _CupertinoDateSheet({required this.initial, required this.withTime});

  @override
  State<_CupertinoDateSheet> createState() => _CupertinoDateSheetState();
}

class _CupertinoDateSheetState extends State<_CupertinoDateSheet> {
  late DateTime _date = widget.initial;
  late int _hour = widget.initial.hour;
  late int _minute = widget.initial.minute;

  @override
  Widget build(BuildContext context) {
    final initial = widget.initial;
    return Container(
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('キャンセル'),
                ),
                CupertinoButton(
                  onPressed: () => Navigator.pop(
                    context,
                    DateTime.utc(
                      _date.year,
                      _date.month,
                      _date.day,
                      widget.withTime ? _hour : 0,
                      widget.withTime ? _minute : 0,
                    ),
                  ),
                  child: const Text(
                    '完了',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: widget.withTime ? 170 : 216,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: DateTime(
                  initial.year,
                  initial.month,
                  initial.day,
                ),
                minimumDate: _firstDate,
                maximumDate: _lastDate,
                onDateTimeChanged: (value) => _date = value,
              ),
            ),
            if (widget.withTime)
              SizedBox(
                height: 150,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: true,
                  // 夏時間の切り替え日に当たらない日付で、時分だけを選ばせる
                  initialDateTime: DateTime(
                    2000,
                    1,
                    1,
                    initial.hour,
                    initial.minute,
                  ),
                  onDateTimeChanged: (value) {
                    _hour = value.hour;
                    _minute = value.minute;
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 同じ画面の中で表示を切り替える（2〜3 択）
class AdaptiveSegments<T extends Object> extends StatelessWidget {
  final Map<T, String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  const AdaptiveSegments({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      return CupertinoSlidingSegmentedControl<T>(
        groupValue: selected,
        onValueChanged: (value) => onChanged(value ?? selected),
        children: {
          for (final MapEntry(:key, :value) in labels.entries) key: Text(value),
        },
      );
    }
    return SegmentedButton<T>(
      segments: [
        for (final MapEntry(:key, :value) in labels.entries)
          ButtonSegment(value: key, label: Text(value)),
      ],
      selected: {selected},
      onSelectionChanged: (value) => onChanged(value.first),
    );
  }
}

/// 下のタブ
class AdaptiveTabItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final IconData cupertinoIcon;
  final IconData cupertinoSelectedIcon;

  const AdaptiveTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.cupertinoIcon,
    required this.cupertinoSelectedIcon,
  });
}

class AdaptiveTabBar extends StatelessWidget {
  final List<AdaptiveTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AdaptiveTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isCupertino(context)) {
      final theme = Theme.of(context);
      return CupertinoTabBar(
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: theme.navigationBarTheme.backgroundColor,
        activeColor: theme.colorScheme.primary,
        inactiveColor: theme.colorScheme.onSurfaceVariant,
        items: [
          for (final item in items)
            BottomNavigationBarItem(
              icon: Icon(item.cupertinoIcon, size: 26),
              activeIcon: Icon(item.cupertinoSelectedIcon, size: 26),
              label: item.label,
            ),
        ],
      );
    }
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: [
        for (final item in items)
          NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.selectedIcon),
            label: item.label,
          ),
      ],
    );
  }
}
