import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/core/mixins/lifecycle_observer_mixin.dart';
import 'package:worldtime/core/services/settings_service.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';

/// デジタル時計Widget（タイマー内蔵）
class DigitalClockWidget extends StatefulWidget {
  final String timezone;
  final DateFormat? dateFormat;
  final TextStyle? textStyle;
  final bool forceShowSeconds; // 設定に関わらず秒を強制表示（詳細画面用）

  const DigitalClockWidget({
    super.key,
    required this.timezone,
    this.dateFormat,
    this.textStyle,
    this.forceShowSeconds = false,
  });

  @override
  State<DigitalClockWidget> createState() => _DigitalClockWidgetState();
}

class _DigitalClockWidgetState extends State<DigitalClockWidget>
    with LifecycleObserverMixin {
  Timer? _timer;
  DateTime? _currentTime;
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
      // タイマーを再起動（秒表示の有無でタイマー間隔が変わるため）
      _startTimer();
    }
  }

  /// タイマーを開始
  void _startTimer() {
    _stopTimer(); // 既存のタイマーを停止

    // 秒を表示する場合は1秒ごと、表示しない場合は1分ごとに更新
    final shouldShowSeconds =
        widget.forceShowSeconds || _settingsService.showSeconds;

    if (shouldShowSeconds) {
      // 秒を表示する場合は1秒ごとに更新
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _updateTime();
      });
    } else {
      // 秒を表示しない場合は1分ごとに更新（分針を進める必要があるため）
      final now = DateTime.now();
      final secondsUntilNextMinute = 60 - now.second;
      _timer = Timer(Duration(seconds: secondsUntilNextMinute), () {
        _updateTime();

        // 以降は1分毎に定期実行
        _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
          _updateTime();
        });
      });
    }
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
      // タイムゾーンエラーを無視（UIは更新しない）
      debugPrint('Error updating time for ${widget.timezone}: $e');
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    
    if (_currentTime == null) {
      // Androidのテキストサイズ設定を無視してオーバーフローを防ぐ
      return TextScaleUtils.noScaling(
        child: Text(
          '--:--',
          style:
              widget.textStyle ??
              TextStyle(
                color: textColor,
                fontSize: 40,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w300, // Light
                // 等幅フォントにするためにtabularFiguresを指定
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
      );
    }

    // 秒を表示するかどうかを判定
    final shouldShowSeconds =
        widget.forceShowSeconds || _settingsService.showSeconds;

    // dateFormatが指定されている場合はそれを使用、なければshowSecondsに応じて切り替え
    final format =
        widget.dateFormat ??
        (shouldShowSeconds ? DateFormat('HH:mm:ss') : DateFormat('HH:mm'));

    // Androidのテキストサイズ設定を無視してオーバーフローを防ぐ
    return TextScaleUtils.noScaling(
      child: Text(
        format.format(_currentTime!),
        style:
            widget.textStyle ??
            TextStyle(
              color: textColor,
              fontSize: 40,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w300, // Light
              // 等幅フォントにするためにtabularFiguresを指定
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
      ),
    );
  }
}
