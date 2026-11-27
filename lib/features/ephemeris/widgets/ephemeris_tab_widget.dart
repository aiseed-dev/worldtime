// lib/features/ephemeris/widgets/ephemeris_tab_widget.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/core/constants/layout_breakpoints.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/ephemeris/utils/ephemeris_utils.dart';

/// 太陽と月タブウィジェット
class EphemerisTabWidget extends StatefulWidget {
  final FavoriteData location;

  const EphemerisTabWidget({super.key, required this.location});

  @override
  State<EphemerisTabWidget> createState() => _EphemerisTabWidgetState();
}

class _EphemerisTabWidgetState extends State<EphemerisTabWidget> {
  late DateTime _selectedDate;
  bool _showMonthlyView = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 日付選択バー
        _buildDateSelector(),
        // 表示切り替え
        _buildViewToggle(),
        // コンテンツ
        Expanded(
          child: _showMonthlyView ? _buildMonthlyView() : _buildDailyView(),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    final tzLocation = tz.getLocation(widget.location.timezone);
    final localDate = tz.TZDateTime.from(_selectedDate, tzLocation);
    final dateFormat = DateFormat('yyyy年M月d日(E)', 'ja');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                _selectedDate = _selectedDate.subtract(const Duration(days: 1));
              });
            },
          ),
          Flexible(
            child: GestureDetector(
              onTap: () => _selectDate(context),
              child: Text(
                dateFormat.format(localDate),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                _selectedDate = _selectedDate.add(const Duration(days: 1));
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildViewToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SegmentedButton<bool>(
        segments: const [
          ButtonSegment(
            value: false,
            label: Text('今日'),
            icon: Icon(Icons.today),
          ),
          ButtonSegment(
            value: true,
            label: Text('1ヶ月'),
            icon: Icon(Icons.calendar_month),
          ),
        ],
        selected: {_showMonthlyView},
        onSelectionChanged: (value) {
          setState(() {
            _showMonthlyView = value.first;
          });
        },
      ),
    );
  }

  Widget _buildDailyView() {
    final lat = widget.location.latitude;
    final lon = widget.location.longitude;
    final elevation = widget.location.elevation;
    final tzLocation = tz.getLocation(widget.location.timezone);
    final localDate = tz.TZDateTime.from(_selectedDate, tzLocation);

    // 日の出/日の入り計算（自前のNOAAアルゴリズム）
    final sunTimes = EphemerisUtils.calculateSunTimes(
      date: localDate,
      latitude: lat,
      longitude: lon,
      elevation: elevation,
    );

    // 月齢計算
    final moonPhase = EphemerisUtils.calculateMoonPhase(localDate);

    final sunCard = _buildSunCard(sunTimes, tzLocation);
    final moonCard = _buildMoonCard(moonPhase);
    final upcomingCard = _buildUpcomingMoonPhases();

    // 幅クラスに応じてカラム数を切り替える（ui-design-rules参照）
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        if (width >= kBreakpointWide) {
          // 3カラム: 太陽 | 月 | 次の月相
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: sunCard),
                const SizedBox(width: 16),
                Expanded(child: moonCard),
                const SizedBox(width: 16),
                Expanded(child: upcomingCard),
              ],
            ),
          );
        }

        if (width >= kBreakpointExpanded) {
          // 2カラム: 太陽+月 | 次の月相
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      sunCard,
                      const SizedBox(height: 16),
                      moonCard,
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: upcomingCard),
              ],
            ),
          );
        }

        // 1カラム（スマホ）
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              sunCard,
              const SizedBox(height: 16),
              moonCard,
              const SizedBox(height: 16),
              upcomingCard,
            ],
          ),
        );
      },
    );
  }

  Widget _buildSunCard(SunTimesData sunTimes, tz.Location tzLocation) {
    final timeFormat = DateFormat('HH:mm');

    String sunriseStr = '---';
    String sunsetStr = '---';
    String dayLengthStr = '---';

    if (sunTimes.sunrise != null) {
      final sunriseLocal = tz.TZDateTime.from(sunTimes.sunrise!, tzLocation);
      sunriseStr = timeFormat.format(sunriseLocal);
    }

    if (sunTimes.sunset != null) {
      final sunsetLocal = tz.TZDateTime.from(sunTimes.sunset!, tzLocation);
      sunsetStr = timeFormat.format(sunsetLocal);
    }

    if (sunTimes.dayLength != null) {
      final hours = sunTimes.dayLength!.inHours;
      final minutes = sunTimes.dayLength!.inMinutes % 60;
      dayLengthStr = '$hours時間${minutes}分';
    }

    // 極夜/白夜の表示
    String? specialNote;
    if (sunTimes.isPolarNight) {
      specialNote = '極夜（太陽が昇らない）';
    } else if (sunTimes.isMidnightSun) {
      specialNote = '白夜（太陽が沈まない）';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.wb_sunny, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  '太陽',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            if (specialNote != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  specialNote,
                  style: TextStyle(
                    color: Colors.orange[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            _buildInfoRow('🌅 日の出', sunriseStr),
            _buildInfoRow('🌇 日の入り', sunsetStr),
            _buildInfoRow('☀️ 昼の長さ', dayLengthStr),
            if (sunTimes.noonElevation != null)
              _buildInfoRow(
                '📐 南中高度',
                '${sunTimes.noonElevation!.toStringAsFixed(1)}°',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoonCard(MoonPhaseData moonPhase) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(moonPhase.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Text(
                  '月',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            _buildInfoRow('月相', '${moonPhase.emoji} ${moonPhase.phaseName}'),
            _buildInfoRow('月齢', moonPhase.age.toStringAsFixed(1)),
            _buildInfoRow(
              '輝面比',
              '${(moonPhase.illumination * 100).toStringAsFixed(0)}%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingMoonPhases() {
    final upcomingPhases =
        EphemerisUtils.getUpcomingMoonPhases(_selectedDate, 4);
    final dateFormat = DateFormat('M/d(E)', 'ja');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  '今後の月相',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            ...upcomingPhases.map((phase) {
              final (date, name, emoji) = phase;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Text(name),
                    const Spacer(),
                    Text(
                      dateFormat.format(date),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyView() {
    // 広い画面ではテーブルを最大幅で中央寄せし、間延びを防ぐ
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < kContentMaxWidth
            ? constraints.maxWidth
            : kContentMaxWidth;
        return Center(
          child: SizedBox(width: width, child: _buildMonthlyColumn()),
        );
      },
    );
  }

  Widget _buildMonthlyColumn() {
    final lat = widget.location.latitude;
    final lon = widget.location.longitude;
    final elevation = widget.location.elevation;
    final tzLocation = tz.getLocation(widget.location.timezone);
    final year = _selectedDate.year;
    final month = _selectedDate.month;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final dateFormat = DateFormat('yyyy年M月');

    return Column(
      children: [
        // 月選択
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    _selectedDate = DateTime(year, month - 1, 1);
                  });
                },
              ),
              Text(
                dateFormat.format(_selectedDate),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    _selectedDate = DateTime(year, month + 1, 1);
                  });
                },
              ),
            ],
          ),
        ),
        // ヘッダー
        Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: const Row(
            children: [
              SizedBox(
                  width: 36, child: Text('日', textAlign: TextAlign.center)),
              Expanded(child: Text('日の出', textAlign: TextAlign.center)),
              Expanded(child: Text('日の入', textAlign: TextAlign.center)),
              Expanded(child: Text('昼時間', textAlign: TextAlign.center)),
              SizedBox(
                  width: 40, child: Text('月', textAlign: TextAlign.center)),
            ],
          ),
        ),
        // リスト
        Expanded(
          child: ListView.builder(
            itemCount: daysInMonth,
            itemBuilder: (context, index) {
              final day = index + 1;
              final date = DateTime(year, month, day);
              final localDate = tz.TZDateTime.from(date, tzLocation);

              // 日の出/日の入り
              final sunTimes = EphemerisUtils.calculateSunTimes(
                date: date,
                latitude: lat,
                longitude: lon,
                elevation: elevation,
              );

              String sunriseStr = '--:--';
              String sunsetStr = '--:--';
              String dayLengthStr = '--:--';

              if (sunTimes.sunrise != null) {
                final sunriseLocal =
                    tz.TZDateTime.from(sunTimes.sunrise!, tzLocation);
                sunriseStr =
                    '${sunriseLocal.hour.toString().padLeft(2, '0')}:${sunriseLocal.minute.toString().padLeft(2, '0')}';
              }

              if (sunTimes.sunset != null) {
                final sunsetLocal =
                    tz.TZDateTime.from(sunTimes.sunset!, tzLocation);
                sunsetStr =
                    '${sunsetLocal.hour.toString().padLeft(2, '0')}:${sunsetLocal.minute.toString().padLeft(2, '0')}';
              }

              if (sunTimes.dayLength != null) {
                final totalMinutes = sunTimes.dayLength!.inMinutes;
                dayLengthStr =
                    '${totalMinutes ~/ 60}:${(totalMinutes % 60).toString().padLeft(2, '0')}';
              }

              // 月齢
              final moonPhase = EphemerisUtils.calculateMoonPhase(date);

              // 曜日で色分け
              final isSaturday = localDate.weekday == DateTime.saturday;
              final isSunday = localDate.weekday == DateTime.sunday;

              return Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.withOpacity(0.2),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      child: Text(
                        '$day',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSunday
                              ? Colors.red
                              : isSaturday
                                  ? Colors.blue
                                  : null,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(sunriseStr, textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12)),
                    ),
                    Expanded(
                      child: Text(sunsetStr, textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12)),
                    ),
                    Expanded(
                      child: Text(dayLengthStr, textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12)),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(
                        moonPhase.emoji,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('ja'),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
}
