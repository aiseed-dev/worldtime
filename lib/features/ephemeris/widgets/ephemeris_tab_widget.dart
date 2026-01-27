// lib/features/ephemeris/widgets/ephemeris_tab_widget.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:solar_calculator/solar_calculator.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/ephemeris/utils/ephemeris_utils.dart';

/// 暦タブウィジェット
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
          child: _showMonthlyView
              ? _buildMonthlyView()
              : _buildDailyView(),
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
          GestureDetector(
            onTap: () => _selectDate(context),
            child: Text(
              dateFormat.format(localDate),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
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
    final lat = widget.location.lat ?? 0.0;
    final lon = widget.location.lon ?? 0.0;
    final tzLocation = tz.getLocation(widget.location.timezone);
    final localDate = tz.TZDateTime.from(_selectedDate, tzLocation);

    // 日の出/日の入り計算
    final instant = Instant(
      year: localDate.year,
      month: localDate.month,
      day: localDate.day,
    );
    final calc = SolarCalculator(instant, lat, lon);

    // 月齢計算
    final moonPhase = EphemerisUtils.calculateMoonPhase(localDate);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 太陽情報
          _buildSunCard(calc, tzLocation),
          const SizedBox(height: 16),
          // 月情報
          _buildMoonCard(moonPhase),
          const SizedBox(height: 16),
          // 次の月相イベント
          _buildUpcomingMoonPhases(),
        ],
      ),
    );
  }

  Widget _buildSunCard(SolarCalculator calc, tz.Location tzLocation) {
    final sunrise = calc.sunriseTime;
    final sunset = calc.sunsetTime;
    final timeFormat = DateFormat('HH:mm');

    DateTime? sunriseLocal;
    DateTime? sunsetLocal;
    Duration? dayLength;

    if (sunrise != null && sunset != null) {
      sunriseLocal = tz.TZDateTime(
        tzLocation,
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        sunrise.hour,
        sunrise.minute,
      );
      sunsetLocal = tz.TZDateTime(
        tzLocation,
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        sunset.hour,
        sunset.minute,
      );
      dayLength = sunsetLocal.difference(sunriseLocal);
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
            _buildInfoRow(
              '🌅 日の出',
              sunriseLocal != null ? timeFormat.format(sunriseLocal) : '---',
            ),
            _buildInfoRow(
              '🌇 日の入り',
              sunsetLocal != null ? timeFormat.format(sunsetLocal) : '---',
            ),
            _buildInfoRow(
              '☀️ 昼の長さ',
              dayLength != null
                  ? '${dayLength.inHours}時間${dayLength.inMinutes % 60}分'
                  : '---',
            ),
            _buildInfoRow(
              '📐 南中高度',
              '${calc.sunNoonElevation.toStringAsFixed(1)}°',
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
    final lat = widget.location.lat ?? 0.0;
    final lon = widget.location.lon ?? 0.0;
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
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: const Row(
            children: [
              SizedBox(width: 40, child: Text('日', textAlign: TextAlign.center)),
              SizedBox(width: 8),
              Expanded(child: Text('日の出', textAlign: TextAlign.center)),
              Expanded(child: Text('日の入', textAlign: TextAlign.center)),
              Expanded(child: Text('昼時間', textAlign: TextAlign.center)),
              SizedBox(width: 50, child: Text('月', textAlign: TextAlign.center)),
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
              final instant = Instant(year: year, month: month, day: day);
              final calc = SolarCalculator(instant, lat, lon);
              final sunrise = calc.sunriseTime;
              final sunset = calc.sunsetTime;

              String sunriseStr = '--:--';
              String sunsetStr = '--:--';
              String dayLengthStr = '--:--';

              if (sunrise != null && sunset != null) {
                sunriseStr =
                    '${sunrise.hour.toString().padLeft(2, '0')}:${sunrise.minute.toString().padLeft(2, '0')}';
                sunsetStr =
                    '${sunset.hour.toString().padLeft(2, '0')}:${sunset.minute.toString().padLeft(2, '0')}';
                final totalMinutes =
                    (sunset.hour * 60 + sunset.minute) -
                    (sunrise.hour * 60 + sunrise.minute);
                dayLengthStr =
                    '${totalMinutes ~/ 60}:${(totalMinutes % 60).toString().padLeft(2, '0')}';
              }

              // 月齢
              final moonPhase = EphemerisUtils.calculateMoonPhase(date);

              // 曜日で色分け
              final isWeekend =
                  localDate.weekday == DateTime.saturday ||
                  localDate.weekday == DateTime.sunday;
              final isSaturday = localDate.weekday == DateTime.saturday;
              final isSunday = localDate.weekday == DateTime.sunday;

              return Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(sunriseStr, textAlign: TextAlign.center),
                    ),
                    Expanded(
                      child: Text(sunsetStr, textAlign: TextAlign.center),
                    ),
                    Expanded(
                      child: Text(dayLengthStr, textAlign: TextAlign.center),
                    ),
                    SizedBox(
                      width: 50,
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
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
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
