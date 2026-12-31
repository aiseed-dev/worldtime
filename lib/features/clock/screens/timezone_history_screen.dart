import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' show TimeZone;
import 'package:worldtime/core/constants/layout_breakpoints.dart';
import 'package:worldtime/core/services/timezone_database.dart';
import 'package:worldtime/core/services/timezone_notes_service.dart';
import 'package:worldtime/core/services/timezone_shared_records.dart';
import 'package:worldtime/features/clock/widgets/timezone_notes_card.dart';
import 'package:worldtime/shared/utils/timezone_history.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';
import 'package:worldtime/shared/widgets/timezone_label.dart';

/// tzdata に記録された、時間帯の変更の歴史
class TimezoneHistoryScreen extends StatefulWidget {
  final String timezone;

  const TimezoneHistoryScreen({super.key, required this.timezone});

  @override
  State<TimezoneHistoryScreen> createState() => _TimezoneHistoryScreenState();
}

class _TimezoneHistoryScreenState extends State<TimezoneHistoryScreen> {
  // 新しい変更から順に見せる
  late final List<TimezoneHistoryItem> _items = getTimezoneHistory(
    widget.timezone,
  ).reversed.toList();
  List<TimezoneNote> _notes = const [];

  /// 記録を借りている、元の地点の名前。自分の記録があれば null
  String? _sharedWith;

  @override
  void initState() {
    super.initState();
    TimezoneNotesService.notesFor(widget.timezone).then((notes) {
      if (mounted) setState(() => _notes = notes);
    });
    TimezoneSharedRecords.sourceNameOf(widget.timezone).then((source) {
      if (mounted) setState(() => _sharedWith = source);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final version = TimezoneDatabase.version;

    return Scaffold(
      appBar: AppBar(title: const Text('変更の歴史')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // 広い画面では、読みやすい幅で中央に置く
          final side = constraints.maxWidth > kBreakpointExpanded
              ? (constraints.maxWidth - kBreakpointExpanded) / 2 + 16
              : 16.0;
          return ListView(
            padding: EdgeInsets.fromLTRB(side, 16, side, 32),
            children: [
              Text(
                widget.timezone,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'タイムゾーンデータ${version == null ? '' : ' $version'}',
                style: muted,
              ),
              if (_sharedWith != null) ...[
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '下の一覧は、$_sharedWithの記録です。'
                        '1970年以後の時刻が同じなので、1つにまとめられています。'
                        'それより前は、この地点の実際の時刻と違うことがあります。',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.6,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (_notes.isNotEmpty) ...[
                const SizedBox(height: 16),
                TimezoneNotesCard(notes: _notes, footer: 'タイムゾーンデータの注釈の要約'),
              ],
              const SizedBox(height: 16),
              if (_items.isEmpty)
                const Text('この地点には、変更の記録がありません。')
              else
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (i, item) in _items.indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        switch (item) {
                          StandardTimeChange() => _StandardTile(item),
                          DaylightTimeSeries() => _DaylightTile(item),
                        },
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'LMTは地方平均時（標準時ができる前の、その土地の太陽に合わせた時刻）です。\n'
                '1970年より前の記録には、推定や、近くの地点の記録で代わりにしたものが含まれます。',
                style: muted,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 略称と UTC との差。略称が「+13」のような数字だけのときは、差だけを書く
String _zoneText(TimeZone zone) {
  final offset = formatUtcOffset(zone.offset);
  return zone.abbreviation.startsWith(RegExp('[+-]'))
      ? offset
      : '${zone.abbreviation} $offset';
}

String _dateTime(DateTime time) =>
    DateFormat('yyyy-MM-dd (E) HH:mm:ss', 'ja').format(time);

/// 時計を動かした量と向き（18分59秒戻す、1時間進める）
String _clockChange(Duration change) {
  final seconds = change.inSeconds.abs();
  final h = seconds ~/ 3600;
  final m = seconds ~/ 60 % 60;
  final s = seconds % 60;
  return '${h > 0 ? '$h時間' : ''}${m > 0 ? '$m分' : ''}${s > 0 ? '$s秒' : ''}'
      '${change.isNegative ? '戻す' : '進める'}';
}

/// 標準時の変更
class _StandardTile extends StatelessWidget {
  final StandardTimeChange item;

  const _StandardTile(this.item);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final before = wallClock(item.at, item.clockBefore);
    final after = wallClock(item.at, item.clockAfter);
    final title = item.isNameOnly
        ? '略称の変更'
        : item.isFirstStandardTime
        ? '標準時の開始'
        : '標準時の変更';

    return ListTile(
      title: Text(
        '${after.year}年　$title',
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_zoneText(item.before)} → ${_zoneText(item.after)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          Text(
            before == after
                ? _dateTime(after)
                // 戻すときは日時が逆に並んで見えるので、向きを言葉で書く
                : '時計を${_clockChange(after.difference(before))}\n'
                      '${_dateTime(before)}\n→ ${_dateTime(after)}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// 夏時間。押すと、年ごとの始まりと終わりを出す
class _DaylightTile extends StatelessWidget {
  final DaylightTimeSeries item;

  const _DaylightTile(this.item);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offset = item.zone.offset;
    final color = TimezoneLabel.colorOf(
      ZoneTimeKind.daylight,
      onDark: theme.brightness == Brightness.dark,
    );
    DateTime startOf(TimezonePeriod p) => wallClock(p.start!, offset);
    DateTime? endOf(TimezonePeriod p) =>
        p.end == null ? null : wallClock(p.end! - 1000, offset);

    final first = startOf(item.periods.first);
    final last = startOf(item.periods.last);
    final end = endOf(item.periods.first);
    final years = item.continues
        ? '${first.year}年〜'
        : first.year == last.year
        ? '${first.year}年'
        : '${first.year}〜${last.year}年';
    final minutes = item.saving.inMinutes;
    final saving = minutes % 60 == 0 ? '${minutes ~/ 60}時間' : '$minutes分';
    // 年をまたいで何年も続いた夏時間では、月だけだと短く見えるので年も書く
    final endText = end == null
        ? ''
        : end.difference(first).inDays > 366
        ? '${end.year}年${end.month}月'
        : end.year > first.year
        ? '翌年${end.month}月'
        : '${end.month}月';

    return Theme(
      // 開いたときに、ExpansionTile が上下に線を足さないようにする
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        title: Text(
          '$years　夏時間',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _zoneText(item.zone),
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
            Text(
              '${first.month}月〜$endText'
              '${minutes > 0 ? '、$saving進める' : ''}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (final period in item.periods.reversed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${_dateTime(startOf(period))}\n'
                '〜 ${endOf(period) == null ? '' : _dateTime(endOf(period)!)}',
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
