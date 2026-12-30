import 'dart:async';
import 'package:flutter/material.dart';
import 'package:worldtime/core/mixins/lifecycle_observer_mixin.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';

/// UTCオフセットと、夏時間中かどうかを表示するWidget（空の色のカードに載せる）
class TimezoneInfoWidget extends StatefulWidget {
  final String timezone;

  const TimezoneInfoWidget({super.key, required this.timezone});

  @override
  State<TimezoneInfoWidget> createState() => _TimezoneInfoWidgetState();
}

class _TimezoneInfoWidgetState extends State<TimezoneInfoWidget>
    with LifecycleObserverMixin {
  Timer? _timer;
  String _utcOffsetText = '';
  bool _hasTimeChange = false;
  bool _isDst = false;
  String _timezone = "";

  @override
  void initState() {
    super.initState();
    _timezone = widget.timezone;
    _hasTimeChange = hasTimeChange(_timezone);
    _updateTime();
    if (_hasTimeChange) {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();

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

    final newTimezoneInfo = getTimezoneDisplayInfo(_timezone);
    // 文字列が変わった場合のみsetState
    if (_utcOffsetText != newTimezoneInfo.utcOffsetText ||
        _isDst != newTimezoneInfo.isDst) {
      setState(() {
        _utcOffsetText = newTimezoneInfo.utcOffsetText;
        _isDst = newTimezoneInfo.isDst;
      });
    }
  }

  @override
  void onAppResumed() {
    _updateTime();
    if (_hasTimeChange) {
      _startTimer();
    }
  }

  @override
  void onAppPaused() {
    if (_hasTimeChange) {
      _stopTimer();
    }
  }

  @override
  void onAppInactive() {}

  @override
  void didUpdateWidget(TimezoneInfoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.timezone != oldWidget.timezone) {
      _timezone = widget.timezone;
      _hasTimeChange = hasTimeChange(_timezone);
      _updateTime();
      // 新しいタイムゾーンに合わせてタイマーを開始/停止する
      if (_hasTimeChange) {
        _startTimer();
      } else {
        _stopTimer();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 夏時間は、昼夜と取り違えないよう印ではなく言葉で出す
    return TextScaleUtils.noScaling(
      child: Text(
        _isDst ? '$_utcOffsetText 夏時間' : _utcOffsetText,
        // 空の色のカードに載せるので、テーマによらず白
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
