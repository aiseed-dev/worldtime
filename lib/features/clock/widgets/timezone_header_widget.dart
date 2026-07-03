// lib/widgets/timezone_header_widget.dart
import 'dart:async';
import 'dart:io' show Platform;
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
        _timezoneInfo?.isDst != newTimezoneInfo.isDst) {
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white70 : Colors.black87;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 上側：時刻情報と時計
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 左側（全体を固定サイズに）
                Expanded(
                  child: TextScaleUtils.noScaling(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 日付
                        Text(
                          _dateString,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Color(0xFFE8E3F5)
                                : Color(0xFF1A202C),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // 時刻（メイン一覧と同じ40px。狭い画面でアナログ時計と
                        // 並べたときだけFittedBoxで自動縮小してはみ出しを防ぐ）
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: DigitalClockWidget(
                            timezone: widget.location.timezone,
                            textStyle: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                            dateFormat: DateFormat('HH:mm:ss'),
                            forceShowSeconds: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // DSTインジケーター
                        if (_timezoneInfo != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // UTCオフセット
                              Flexible(
                                child: Text(
                                  _timezoneInfo!.utcOffsetText,
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              // サマータイム表示
                              if (_timezoneInfo!.hasDst)
                                Icon(
                                  Icons.wb_sunny,
                                  size: 18,
                                  color: _timezoneInfo!.isDst
                                      ? (isDark
                                            ? Colors.amber[300]
                                            : Colors.orange[700])
                                      : Colors.grey,
                                  shadows: [
                                    Shadow(
                                      color: isDark
                                          ? Colors.black.withOpacity(0.5)
                                          : Colors.white.withOpacity(0.5),
                                      blurRadius: 2,
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        // nameEn
                        if (widget.location.nameEn != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            widget.location.nameEn!,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Color(0xFFD1CDE0)
                                  : Color(0xFF4A5568),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // 右側：アナログ時計（詳細画面では秒針を常に表示）
                AnalogClockWidget(
                  timezone: widget.location.timezone,
                  size: 120,
                  forceShowSeconds: true,
                ),
              ],
            ),
            const SizedBox(height: 24),
            // 下側：詳細情報
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // UTC差
                Text(
                  '協定世界時との時差: UTC${getUtcOffsetString(widget.location.timezone, _millisecondsSinceEpoch)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Color(0xFFE8E3F5) : Color(0xFF1A202C),
                  ),
                ),
                // 基準地点との時差
                if (_timeDifferenceString != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _timeDifferenceString!,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Color(0xFFE8E3F5) : Color(0xFF1A202C),
                    ),
                  ),
                ],
                if (widget.location.timezone == widget.baseLocation?.timezone &&
                    !kIsWeb &&
                    (Platform.isWindows ||
                        Platform.isMacOS ||
                        Platform.isLinux)) ...[
                  // 基準地点の場合：NTPチェックボタン
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          showNtpCheckDialog(context, widget.location.timezone),
                      icon: const Icon(Icons.access_time, size: 20),
                      label: const Text('時計の精度を確認'),
                      style: OutlinedButton.styleFrom(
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
    );
  }
}
