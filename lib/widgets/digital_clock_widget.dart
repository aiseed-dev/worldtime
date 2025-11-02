import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import '../mixins/lifecycle_observer_mixin.dart';

/// デジタル時計Widget（タイマー内蔵）
class DigitalClockWidget extends StatefulWidget {
  final String timezone;
  final DateFormat? dateFormat;
  final TextStyle? textStyle;

  const DigitalClockWidget({
    super.key,
    required this.timezone,
    this.dateFormat,
    this.textStyle,
  });

  @override
  State<DigitalClockWidget> createState() => _DigitalClockWidgetState();
}

class _DigitalClockWidgetState extends State<DigitalClockWidget> with LifecycleObserverMixin {
  Timer? _timer;
  DateTime? _currentTime;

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
      final now = tz.TZDateTime.now(location);

      setState(() {
        _currentTime = now;
      });
    } catch (e) {
      print('error');
    }
  }

  @override
  void onAppResumed() {
    // アプリが再開されたらタイマーを再開し、時刻を更新
    _updateTime();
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
    //_stopTimer();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentTime == null) {
      return Text(
        '--:--',
        style: widget.textStyle ??
            const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.w200,
            ),
      );
    }

    return Text(
      widget.dateFormat == null
      ? DateFormat('HH:mm').format(_currentTime!)
      : widget.dateFormat!.format(_currentTime!),
      style: widget.textStyle ??
          const TextStyle(
            color: Colors.white,
            fontSize: 48,
            fontWeight: FontWeight.w200,
          ),
    );
  }
}