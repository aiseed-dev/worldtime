import 'dart:async';
import 'package:flutter/material.dart';
import 'package:worldtime/core/mixins/lifecycle_observer_mixin.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';

/// UTCオフセットと昼夜・DSTアイコンを表示するWidget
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
  bool _hasDst = false;
  String? _emoji;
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
        _hasDst != newTimezoneInfo.hasDst ||
        _isDst != newTimezoneInfo.isDst) {
      setState(() {
        _utcOffsetText = newTimezoneInfo.utcOffsetText;
        _hasDst = newTimezoneInfo.hasDst;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ダークモードに応じた色設定
    final textColor = isDark ? Colors.white70 : Colors.black87;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // UTCオフセット（固定サイズ、縮小可能）
        Flexible(
          child: TextScaleUtils.noScaling(
            child: Text(
              _utcOffsetText,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: 6),
        // サマータイム表示
        if (_hasDst)
          Icon(
            Icons.wb_sunny,
            size: 18,
            color: _isDst
                ? (isDark ? Colors.amber[300] : Colors.orange[700])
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
    );
  }
}
