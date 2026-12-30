import 'package:flutter/material.dart';
import 'package:worldtime/features/clock/models/clock_type.dart';
import 'package:worldtime/core/services/settings_service.dart';
import 'analog_clock_widget.dart';
import 'digital_clock_widget.dart';

/// 時計の表示部分（右側）を表示するWidget（振り分けのみ。空の色のカードに載せる）
class ClockFaceWidget extends StatefulWidget {
  final String timezone;

  const ClockFaceWidget({super.key, required this.timezone});

  /// アナログ時計の大きさ
  static const double analogSize = 110;

  /// 今の設定で時計が占める幅（一覧カードのレイアウト判定用）
  static double layoutWidth() {
    final settings = SettingsService.instance;
    if (settings.clockType == ClockType.analog) return analogSize;
    final painter = TextPainter(
      text: TextSpan(
        text: settings.showSeconds ? '00:00:00' : '00:00',
        style: DigitalClockWidget.baseStyle,
      ),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  State<ClockFaceWidget> createState() => _ClockFaceWidgetState();
}

class _ClockFaceWidgetState extends State<ClockFaceWidget> {
  final _settingsService = SettingsService.instance;

  @override
  void initState() {
    super.initState();
    // 設定変更を監視
    _settingsService.addListener(_onSettingsChanged);
  }

  void _onSettingsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _settingsService.removeListener(_onSettingsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 設定から時計タイプを取得
    if (_settingsService.clockType == ClockType.analog) {
      return AnalogClockWidget(
        timezone: widget.timezone,
        size: ClockFaceWidget.analogSize, // デフォルト120から縮小してオーバーフロー防止
        onSky: true,
      );
    } else {
      return DigitalClockWidget(
        timezone: widget.timezone,
        textStyle: const TextStyle(color: Colors.white),
      );
    }
  }
}
