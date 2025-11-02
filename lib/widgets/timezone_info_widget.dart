import 'dart:async';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import '../mixins/lifecycle_observer_mixin.dart';
import '../utils/timezone_utils.dart';

/// UTCオフセットと昼夜・DSTアイコンを表示するWidget
class TimezoneInfoWidget extends StatefulWidget {
  final String timezone;

  const TimezoneInfoWidget({
    super.key,
    required this.timezone,
  });

  @override
  State<TimezoneInfoWidget> createState() => _TimezoneInfoWidgetState();
}

class _TimezoneInfoWidgetState extends State<TimezoneInfoWidget> with LifecycleObserverMixin {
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
    if (_hasTimeChange){
      _stopTimer();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();

    final now = DateTime.now();
    final secondsUntilNext15Minute = 901 - (60 * (now.minute % 15) + now.second);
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
    if (
      _utcOffsetText != newTimezoneInfo.utcOffsetText ||
      _emoji != newTimezoneInfo.emoji ||
      _hasDst != newTimezoneInfo.hasDst ||
      _isDst != newTimezoneInfo.isDst) {
      setState(() {
        _utcOffsetText = newTimezoneInfo.utcOffsetText;
        _emoji = newTimezoneInfo.emoji;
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
  void onAppInactive() {
  }

  @override
  void didUpdateWidget(TimezoneInfoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.timezone != oldWidget.timezone) {
      _timezone = widget.timezone;
      _hasTimeChange = hasTimeChange(_timezone);
      _updateTime();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ダークモードに応じた色設定
    final textColor = isDark
        ? Colors.white70
        : Colors.black87;

    final emojiColor = _isDst
        ? (isDark ? Colors.orangeAccent : Colors.orange)
        : (isDark ? Colors.lightBlueAccent : Colors.blue);

    return Row(
      children: [
        // UTCオフセット
        Text(
          _utcOffsetText,
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 6),
        // サマータイム表示
        if (_hasDst)
          Text(
            _emoji??'',
            style: TextStyle(
              fontSize: 16,
              color: emojiColor,
              shadows: [
                Shadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.5)
                      : Colors.white.withOpacity(0.5),
                  blurRadius: 2,
                )
              ],
            ),
          ),
      ],
    );
  }
}