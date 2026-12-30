import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/core/constants/app_version.dart';

void main() {
  test('画面に出す版が pubspec.yaml と同じ', () {
    final version = RegExp(
      r'^version:\s*([^+\s]+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1);
    expect(appVersion, version);
  });
}
