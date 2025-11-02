import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_analog_clock/flutter_analog_clock.dart';
import 'package:timezone/timezone.dart' as tz;
import '../mixins/lifecycle_observer_mixin.dart';

/// アナログ時計Widget（タイマー内蔵）
class AnalogClockWidget extends StatefulWidget {
  final String timezone;
  final double size; // 時計のサイズ
  final bool? isDark; // ダークモード指定（nullの場合はThemeから取得）

  const AnalogClockWidget({
    super.key,
    required this.timezone,
    this.size = 120,
    this.isDark,
  });

  @override
  State<AnalogClockWidget> createState() => _AnalogClockWidgetState();
}

class _AnalogClockWidgetState extends State<AnalogClockWidget> with LifecycleObserverMixin {
  Timer? _timer;
  DateTime? _currentTime;
  String _abbr = '';


  @override
  void initState() {
    super.initState();
    _updateTime();
    _startTimer();
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  /// タイマーを開始
  void _startTimer() {
    _stopTimer(); // 既存のタイマーを停止
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });
  }

  /// タイマーを停止
  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// 現在時刻を更新
  void _updateTime() {
    if (!mounted) return;

    try {
      // timezone パッケージを使用して時刻を計算
      final location = tz.getLocation(widget.timezone);
      final tzInstant = location.lookupTimeZone(DateTime.now().millisecondsSinceEpoch);
      final new_abbr = tzInstant.timeZone.abbreviation;
      if (_abbr != new_abbr) {
        _abbr = new_abbr;
        setState(() {
          _currentTime = tz.TZDateTime.now(location);
        });
      }
    }catch (e) {
    }
  }

  @override
  void onAppResumed() {
    // アプリが再開されたらタイマーを再開し、時刻を更新
    final location = tz.getLocation(widget.timezone);
    setState(() {
      _currentTime = tz.TZDateTime.now(location);
    });
    _startTimer();
  }

  @override
  void onAppPaused() {
    // アプリが一時停止されたらタイマーを停止
    _stopTimer();
  }

  @override
  void onAppInactive() {
    // 非アクティブ時もタイマーを停止
    _stopTimer();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentTime == null) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    // ダークモード判定（明示的に指定されていればそれを使用、なければThemeから取得）
    final isDark = widget.isDark ?? (Theme.of(context).brightness == Brightness.dark);

    // ダークモードに応じて色を設定
    final dialColor = isDark ? Color(0xFF2D3748) : Colors.white;
    final dialBorderColor = isDark ? Color(0xFF4A5568) : Colors.black87;
    final markingColor = isDark ? Color(0xFF90CDF4) : Colors.black54;
    final hourNumberColor = isDark ? Colors.white : Colors.black87;
    final hourHandColor = isDark ? Color(0xFFE2E8F0) : Colors.black87;
    final minuteHandColor = isDark ? Color(0xFFE2E8F0) : Colors.black87;
    final secondHandColor = isDark ? Color(0xFFFF7070) : Colors.redAccent;
    final centerPointColor = isDark ? Colors.white : Colors.black87;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnalogClock(
        key: ValueKey(_currentTime!.millisecondsSinceEpoch),
        dateTime: _currentTime!,
        isKeepTime: true,
        dialColor: dialColor,
        dialBorderColor: dialBorderColor,  // 追加した変数を使用
        dialBorderWidthFactor: 0.02,
        markingColor: markingColor,
        hourNumberColor: hourNumberColor,
        hourHandColor: hourHandColor,
        minuteHandColor: minuteHandColor,
        secondHandColor: secondHandColor,
        centerPointColor: centerPointColor,
      ),
    );
  }
}