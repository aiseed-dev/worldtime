import 'package:flutter/material.dart';
import '../models/clock_type.dart';
import '../services/settings_service.dart';
import 'analog_clock_widget.dart';
import 'digital_clock_widget.dart';

/// 時計の表示部分（右側）を表示するWidget（振り分けのみ）
class ClockFaceWidget extends StatefulWidget {
  final String timezone;

  const ClockFaceWidget({super.key, required this.timezone});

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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 設定から時計タイプを取得
    if (_settingsService.clockType == ClockType.analog) {
      return AnalogClockWidget(timezone: widget.timezone);
    } else {
      return DigitalClockWidget(
        timezone: widget.timezone,
        textStyle: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontSize: 48,
          fontWeight: FontWeight.w300,
        ),
      );
    }
  }
}
