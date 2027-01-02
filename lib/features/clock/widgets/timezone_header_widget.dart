// lib/widgets/timezone_header_widget.dart
import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/core/mixins/lifecycle_observer_mixin.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/features/clock/widgets/digital_clock_widget.dart';
import 'package:worldtime/features/clock/widgets/analog_clock_widget.dart';
import 'package:worldtime/features/settings/widgets/ntp_check_dialog.dart';
import 'package:worldtime/shared/widgets/sky_background.dart';
import 'package:worldtime/shared/widgets/timezone_label.dart';

const double _analogMaxSize = 140;
const double _analogMinSize = 88;
const double _clockGap = 16;

const TextStyle _timeStyle = TextStyle(
  color: Colors.white,
  fontSize: 40,
  fontWeight: FontWeight.bold,
);

/// 時刻の横に置くアナログ時計の大きさ。小さくなりすぎるときは null（下に置く）
double? analogClockSizeBeside({
  required double maxWidth,
  required double textWidth,
}) {
  final room = maxWidth - textWidth - _clockGap;
  if (room < _analogMinSize) return null;
  return math.min(room, _analogMaxSize);
}

/// タイムゾーンヘッダー（時計と詳細情報を統合）
class TimezoneHeaderWidget extends StatefulWidget {
  final FavoriteData location;
  final FavoriteData? baseLocation;

  const TimezoneHeaderWidget({
    super.key,
    required this.location,
    this.baseLocation,
  });

  @override
  State<TimezoneHeaderWidget> createState() => _TimezoneHeaderWidgetState();
}

class _TimezoneHeaderWidgetState extends State<TimezoneHeaderWidget>
    with LifecycleObserverMixin {
  Timer? _timer;
  int _millisecondsSinceEpoch = 0;

  // 表示する文字列（変更検知用）
  String _dateString = '';
  String _timezoneName = '';
  String? _timeDifferenceString;

  // タイムゾーン情報（DST含む）
  TimezoneDisplayInfo? _timezoneInfo;

  @override
  void initState() {
    super.initState();
    // 日付は日替わりで必ず変化するため、DST遷移の有無に関わらずタイマーで更新する
    _updateStrings();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    // 15分おきに更新
    final now = DateTime.now();
    final secondsUntilNext5Minute = 901 - (60 * (now.minute % 15) + now.second);
    _timer = Timer(Duration(seconds: secondsUntilNext5Minute), () {
      if (mounted) {
        _updateStrings();
        _timer = Timer.periodic(const Duration(minutes: 15), (timer) {
          _updateStrings();
        });
      }
    });
  }

  void _updateStrings() {
    if (!mounted) return;
    _millisecondsSinceEpoch = DateTime.now().millisecondsSinceEpoch;
    // 新しい文字列を計算
    final currentTime = getCurrentTimeInTimezone(widget.location.timezone);
    final newDateString = currentTime != null
        ? getDateString(currentTime)
        : 'Error';
    final newTimezoneName =
        getTimezoneName(widget.location.timezone, _millisecondsSinceEpoch) ??
        'Error';

    final newTimeDifferenceString = getTimeDifferenceString(
      widget.location.timezone,
      widget.location.name,
      widget.baseLocation?.timezone,
      widget.baseLocation?.name,
      _millisecondsSinceEpoch,
    );
    final newTimezoneInfo = getTimezoneDisplayInfo(widget.location.timezone);

    // 文字列が変わった場合のみsetState
    if (_dateString != newDateString ||
        _timezoneName != newTimezoneName ||
        _timeDifferenceString != newTimeDifferenceString ||
        _timezoneInfo?.utcOffsetText != newTimezoneInfo.utcOffsetText ||
        _timezoneInfo?.kind != newTimezoneInfo.kind) {
      setState(() {
        _dateString = newDateString;
        _timezoneName = newTimezoneName;
        _timeDifferenceString = newTimeDifferenceString;
        _timezoneInfo = newTimezoneInfo;
      });
    }
  }

  @override
  void onAppResumed() {
    _updateStrings();
    _startTimer();
  }

  @override
  void onAppPaused() {
    _timer?.cancel();
  }

  @override
  void onAppInactive() {}

  /// デジタル時刻の横にアナログ時計を置く。
  /// 横に置く幅がない画面では、アナログ時計を下の中央に置く。
  Widget _buildClocks() {
    final info = _timezoneInfo;
    final label = info == null
        ? null
        : TimezoneLabel(
            text: info.utcOffsetText,
            kind: info.kind,
            onSky: true,
            showName: true,
          );
    final nameEn = widget.location.nameEn;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 日付
        Text(
          _dateString,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        // 時刻（メイン一覧と同じ40px固定）
        DigitalClockWidget(
          timezone: widget.location.timezone,
          textStyle: _timeStyle,
          dateFormat: DateFormat('HH:mm:ss'),
          forceShowSeconds: true,
        ),
        const SizedBox(height: 8),
        // 時間帯（夏時間かどうかは色で見分ける）
        ?label,
        // 長い英語名は折り返す
        if (nameEn != null) ...[
          const SizedBox(height: 8),
          Text(
            nameEn,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final base = DefaultTextStyle.of(context).style;
        final textWidth = math.max(
          _widthOf(
            '00:00:00',
            base.merge(DigitalClockWidget.baseStyle).merge(_timeStyle),
          ),
          label == null
              ? 0.0
              : _widthOf(label.displayText, base.merge(label.textStyle)),
        );
        final besideSize = analogClockSizeBeside(
          maxWidth: constraints.maxWidth,
          textWidth: textWidth,
        );
        Widget clock(double size) => AnalogClockWidget(
          timezone: widget.location.timezone,
          size: size,
          forceShowSeconds: true,
          onSky: true,
        );

        if (besideSize != null) {
          return Row(
            children: [
              Expanded(child: texts),
              const SizedBox(width: _clockGap),
              clock(besideSize),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            texts,
            const SizedBox(height: 16),
            Center(child: clock(_analogMaxSize)),
          ],
        );
      },
    );
  }

  double _widthOf(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    // 空の色の上に載せるので、文字はテーマによらず白
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SkyBackground(
        latitude: widget.location.latitude,
        longitude: widget.location.longitude,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 上側：時刻情報とアナログ時計
              TextScaleUtils.noScaling(child: _buildClocks()),
              const SizedBox(height: 24),
              // 下側：詳細情報
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // UTC差
                  Text(
                    '協定世界時との時差: UTC${getUtcOffsetString(widget.location.timezone, _millisecondsSinceEpoch)}',
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                  // 基準地点との時差
                  if (_timeDifferenceString != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _timeDifferenceString!,
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ],
                  if (widget.location.timezone ==
                          widget.baseLocation?.timezone &&
                      !kIsWeb &&
                      (Platform.isWindows ||
                          Platform.isMacOS ||
                          Platform.isLinux)) ...[
                    // 基準地点の場合：NTPチェックボタン
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: OutlinedButton.icon(
                        onPressed: () => showNtpCheckDialog(
                          context,
                          widget.location.timezone,
                        ),
                        icon: const Icon(Icons.access_time, size: 20),
                        label: const Text('時計の精度を確認'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
