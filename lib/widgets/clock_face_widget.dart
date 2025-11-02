import 'package:flutter/material.dart';
import '../models/clock_type.dart';
import 'analog_clock_widget.dart';
import 'digital_clock_widget.dart';

/// 時計の表示部分（右側）を表示するWidget（振り分けのみ）
class ClockFaceWidget extends StatelessWidget {
  final String timezone;
  final ClockType clockType;

  const ClockFaceWidget({
    super.key,
    required this.timezone,
    this.clockType = ClockType.analog,
  });

  @override
  Widget build(BuildContext context) {
    if (clockType == ClockType.analog) {
      return AnalogClockWidget(timezone: timezone);
    } else {
      return DigitalClockWidget(timezone: timezone);
    }
  }
}