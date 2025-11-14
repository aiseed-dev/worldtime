// lib/models/clock_type.dart
import 'package:flutter/material.dart';

enum ClockType {
  digital,
  analog;

  String get displayName {
    switch (this) {
      case ClockType.digital:
        return 'デジタル時計';
      case ClockType.analog:
        return 'アナログ時計';
    }
  }

  IconData get icon {
    switch (this) {
      case ClockType.digital:
        return Icons.access_time;
      case ClockType.analog:
        return Icons.access_time_outlined;
    }
  }
}