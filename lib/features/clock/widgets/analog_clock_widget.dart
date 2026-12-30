import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_analog_clock/flutter_analog_clock.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/core/mixins/lifecycle_observer_mixin.dart';
import 'package:worldtime/core/services/settings_service.dart';

/// アナログ時計Widget（タイマー内蔵）
class AnalogClockWidget extends StatefulWidget {
  final String timezone;
  final double size; // 時計のサイズ
  final bool forceShowSeconds; // 設定に関わらず秒針を強制表示（詳細画面用）
  final bool onSky; // 空の色のカードに載せるか（文字盤を透かし、針を白にする）

  const AnalogClockWidget({
    super.key,
    required this.timezone,
    this.size = 120,
    this.forceShowSeconds = false,
    this.onSky = false,
  });

  @override
  State<AnalogClockWidget> createState() => _AnalogClockWidgetState();
}

class _AnalogClockWidgetState extends State<AnalogClockWidget>
    with LifecycleObserverMixin {
  Timer? _timer;
  DateTime? _currentTime;
  String _abbr = '';
  final SettingsService _settingsService = SettingsService.instance;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _startTimer();
    // SettingsServiceの変更を監視
    _settingsService.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    _stopTimer();
    _settingsService.removeListener(_onSettingsChanged);
    super.dispose();
  }

  /// 設定変更時のコールバック
  void _onSettingsChanged() {
    if (mounted) {
      setState(() {
        // showSecondsの変更を反映するために再ビルド
      });
    }
  }

  @override
  void didUpdateWidget(AnalogClockWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // タイムゾーンが変わったら即座に時刻を再計算
    // （略称の比較だけだと同一略称の別ゾーン間で更新されない）
    if (widget.timezone != oldWidget.timezone) {
      _abbr = '';
      _updateTime();
    }
  }

  /// タイマーを開始
  void _startTimer() {
    _stopTimer(); // 既存のタイマーを停止

    // 最初のタイマー: 次の15分刻みの時刻まで待機
    final now = DateTime.now();
    final secondsUntilNext15Minute =
        901 - (60 * (now.minute % 15) + now.second);
    _timer = Timer(Duration(seconds: secondsUntilNext15Minute), () {
      _updateTime();

      // 以降は15分毎に定期実行
      _timer = Timer.periodic(const Duration(minutes: 15), (timer) {
        _updateTime();
      });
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
      final tzInstant = location.lookupTimeZone(
        DateTime.now().millisecondsSinceEpoch,
      );
      final newAbbr = tzInstant.timeZone.abbreviation;
      if (_abbr != newAbbr) {
        _abbr = newAbbr;
        setState(() {
          _currentTime = tz.TZDateTime.now(location);
        });
      }
    } catch (e) {
      // タイムゾーンエラーを無視（UIは更新しない）
      debugPrint('Error updating time for ${widget.timezone}: $e');
    }
  }

  @override
  void onAppResumed() {
    // アプリが再開されたらタイマーを再開し、時刻を更新
    try {
      final location = tz.getLocation(widget.timezone);
      setState(() {
        _currentTime = tz.TZDateTime.now(location);
      });
    } catch (e) {
      debugPrint('Error updating time for ${widget.timezone}: $e');
    }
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

    // ダークモード判定
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 空の色の上では白い針、それ以外はテーマに応じた色
    final light = widget.onSky || isDark;
    final dialColor = widget.onSky
        ? const Color(0x26000000)
        : isDark
        ? const Color(0xFF2C2C2E)
        : Colors.white;
    final dialBorderColor = widget.onSky
        ? Colors.white
        : isDark
        ? const Color(0xFF636366)
        : Colors.black87;
    final markingColor = light ? Colors.white70 : Colors.black54;
    final hourNumberColor = light ? Colors.white : Colors.black87;
    final hourHandColor = light ? Colors.white : Colors.black87;
    final minuteHandColor = light ? Colors.white : Colors.black87;
    // 秒針の色: forceShowSecondsまたはshowSecondsがtrueの場合に表示
    final shouldShowSeconds =
        widget.forceShowSeconds || _settingsService.showSeconds;
    final secondHandColor = shouldShowSeconds
        ? (widget.onSky
              ? const Color(0xFFFFD166)
              : isDark
              ? const Color(0xFFFF7070)
              : Colors.redAccent)
        : Colors.transparent;
    final centerPointColor = light ? Colors.white : Colors.black87;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnalogClock(
        key: ValueKey(_currentTime!.millisecondsSinceEpoch),
        dateTime: _currentTime!,
        isKeepTime: true,
        dialColor: dialColor,
        dialBorderColor: dialBorderColor, // 追加した変数を使用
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
