import 'dart:async';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import 'package:worldtime/core/mixins/lifecycle_observer_mixin.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';

/// 基準地点との時差を表示するWidget
class TimeDifferenceWidget extends StatefulWidget {
  final String localTimezone;
  final String baseTimezone;
  final String locationID;
  final String baseLocationID;

  const TimeDifferenceWidget({
    super.key,
    required this.localTimezone,
    required this.baseTimezone,
    required this.locationID,
    required this.baseLocationID,
  });

  @override
  State<TimeDifferenceWidget> createState() => _TimeDifferenceWidgetState();
}

class _TimeDifferenceWidgetState extends State<TimeDifferenceWidget>
    with LifecycleObserverMixin {
  Timer? _timer;
  String _dayDiffText = '';
  String _localTimezone = '';
  String _baseTimezone = '';
  String _locationID = '';
  String _baseLocationID = '';

  @override
  void initState() {
    super.initState();
    _localTimezone = widget.localTimezone;
    _baseTimezone = widget.baseTimezone;
    _locationID = widget.locationID;
    _baseLocationID = widget.baseLocationID;
    _updateTime();
    _startTimer();
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  void _startTimer() {
    _stopTimer();

    final now = DateTime.now();
    final secondsUntilNext15Minute =
        901 - (60 * (now.minute % 15) + now.second);
    _timer = Timer(Duration(seconds: secondsUntilNext15Minute), () {
      if (mounted) {
        _updateTime();
        _timer = Timer.periodic(const Duration(minutes: 15), (timer) {
          _updateTime();
        });
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _updateTime() {
    if (!mounted) return;

    try {
      final newDayDiffText = _getDiffText();
      if (_dayDiffText != newDayDiffText) {
        setState(() {
          _dayDiffText = newDayDiffText;
        });
      }
    } catch (e) {
      // タイムゾーンエラーを無視（UIは更新しない）
      debugPrint('Error updating time difference: $e');
    }
  }

  @override
  void onAppResumed() {
    _updateTime();
    _startTimer();
  }

  @override
  void onAppPaused() {
    _stopTimer();
  }

  @override
  void onAppInactive() {}

  @override
  void didUpdateWidget(TimeDifferenceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.localTimezone != oldWidget.localTimezone ||
        widget.baseTimezone != oldWidget.baseTimezone ||
        widget.locationID != oldWidget.locationID ||
        widget.baseLocationID != oldWidget.baseLocationID) {
      _localTimezone = widget.localTimezone;
      _baseTimezone = widget.baseTimezone;
      _locationID = widget.locationID;
      _baseLocationID = widget.baseLocationID;
      _updateTime();
    }
  }

  String _getDiffText() {
    final localLoc = tz.getLocation(_localTimezone);
    final localTime = tz.TZDateTime.now(localLoc);
    if (_locationID == _baseLocationID) {
      return DateFormat('MM月dd日(E)', 'ja').format(localTime);
    }
    final baseLoc = tz.getLocation(_baseTimezone);
    final baseTime = tz.TZDateTime.now(baseLoc);
    final diff = (localTime.timeZoneOffset - baseTime.timeZoneOffset);
    // 月・年境界でも正しく比較できるよう、日付同士の差を取る
    // （day同士の引き算だと 6/30 と 7/1 が「29日差」になる）
    final localDate = DateTime.utc(localTime.year, localTime.month, localTime.day);
    final baseDate = DateTime.utc(baseTime.year, baseTime.month, baseTime.day);
    final dayDiff = localDate.difference(baseDate).inDays;
    return '${getDayDiffText(dayDiff)} ${formatOffsetJA(diff)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ダークモードに応じた色設定
    final textColor = isDark ? Colors.white70 : Colors.black87;

    return TextScaleUtils.noScaling(
      child: Text(
        _dayDiffText,
        style: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
