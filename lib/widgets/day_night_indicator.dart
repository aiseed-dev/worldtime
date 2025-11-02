import 'package:flutter/material.dart';

/// 昼夜を示すアイコンWidget
class DayNightIndicator extends StatelessWidget {
  final DateTime currentTime;

  const DayNightIndicator({
    super.key,
    required this.currentTime,
  });

  bool get _isDayTime => currentTime.hour >= 6 && currentTime.hour < 18;

  @override
  Widget build(BuildContext context) {
    return Icon(
      _isDayTime ? Icons.wb_sunny : Icons.nights_stay,
      color: _isDayTime ? Colors.orange : Colors.blueAccent,
      size: 18,
    );
  }
}