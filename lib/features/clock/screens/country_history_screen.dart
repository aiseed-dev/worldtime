import 'package:flutter/material.dart';
import 'package:worldtime/core/constants/layout_breakpoints.dart';
import 'package:worldtime/core/services/country_time_system_service.dart';
import 'package:worldtime/core/services/timezone_notes_service.dart';
import 'package:worldtime/core/services/timezone_shared_records.dart';
import 'package:worldtime/features/clock/screens/timezone_history_screen.dart';
import 'package:worldtime/features/clock/widgets/timezone_notes_card.dart';

/// 同じ時間帯を使う地点のまとまり（例: アメリカの東部時間）
typedef CountryHistoryGroup = ({
  String title,
  List<({String timezone, String name})> places,
});

/// 都市名に州名を添える（モンティチェロ（ケンタッキー州））
///
/// 名前に「（ハワイ）」などが付いていれば、かっこを重ねずに 1 つにまとめる。
String placeNameWithState(String name, String? stateName) {
  final state = stateName?.trim() ?? '';
  if (state.isEmpty) return name;
  final match = RegExp(r'^(.+)（(.+)）$').firstMatch(name);
  if (match == null) return '$name（$state）';
  final note = match[2]!;
  return state.startsWith(note)
      ? '${match[1]}（$state）'
      : '${match[1]}（$note、$state）';
}

/// 国の時刻の制度の特徴と、地域ごとの変更の歴史
class CountryHistoryScreen extends StatefulWidget {
  final String countryCode;
  final String countryName;
  final List<CountryHistoryGroup> groups;

  const CountryHistoryScreen({
    super.key,
    required this.countryCode,
    required this.countryName,
    required this.groups,
  });

  @override
  State<CountryHistoryScreen> createState() => _CountryHistoryScreenState();
}

class _CountryHistoryScreenState extends State<CountryHistoryScreen> {
  CountryTimeSystem? _system;

  /// 地点ごとの短い説明（経緯の見出し、または記録の元の地点）
  Map<String, String> _summaries = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final system = await CountryTimeSystemService.systemOf(widget.countryCode);
    final summaries = <String, String>{};
    for (final group in widget.groups) {
      for (final place in group.places) {
        final notes = await TimezoneNotesService.notesFor(place.timezone);
        if (notes.isNotEmpty) {
          summaries[place.timezone] = notes.map((n) => n.title).join('、');
          continue;
        }
        final source = await TimezoneSharedRecords.sourceNameOf(place.timezone);
        if (source != null) summaries[place.timezone] = '$sourceの記録と共通';
      }
    }
    if (!mounted) return;
    setState(() {
      _system = system;
      _summaries = summaries;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final system = _system;
    final heading = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.bold,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.countryName}の変更の歴史',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // 広い画面では、読みやすい幅で中央に置く
          final side = constraints.maxWidth > kBreakpointExpanded
              ? (constraints.maxWidth - kBreakpointExpanded) / 2 + 16
              : 16.0;
          return ListView(
            padding: EdgeInsets.fromLTRB(side, 16, side, 32),
            children: [
              if (system != null) ...[
                Text('制度の特徴', style: heading),
                const SizedBox(height: 8),
                TimezoneNotesCard(
                  notes: system.points,
                  footer:
                      '出典: ${system.sources.join('、')}\n'
                      '${system.checked} に確認した内容です。',
                ),
                const SizedBox(height: 24),
              ],
              Text('地域ごとの歴史', style: heading),
              for (final group in widget.groups) ...[
                const SizedBox(height: 12),
                if (group.title.isNotEmpty) ...[
                  Text(
                    group.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (i, place) in group.places.indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        _placeTile(context, place),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _placeTile(
    BuildContext context,
    ({String timezone, String name}) place,
  ) {
    final summary = _summaries[place.timezone];
    return ListTile(
      title: Text(place.name),
      subtitle: summary == null ? null : Text(summary),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => TimezoneHistoryScreen(timezone: place.timezone),
        ),
      ),
    );
  }
}
