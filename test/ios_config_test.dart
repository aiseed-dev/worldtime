import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// iOS の設定漏れは手元の Linux ではビルドで気づけないので、ここで確かめる
void main() {
  final plist = File('ios/Runner/Info.plist').readAsStringSync();
  final appDelegate = File('ios/Runner/AppDelegate.swift').readAsStringSync();

  test('カレンダーの許可に要る説明文がある', () {
    for (final key in [
      'NSCalendarsUsageDescription',
      'NSCalendarsFullAccessUsageDescription',
    ]) {
      expect(
        plist,
        matches(RegExp('<key>$key</key>\\s*<string>[^<]+</string>')),
        reason: key,
      );
    }
  });

  test('UIScene に対応している', () {
    expect(plist, contains('<key>UIApplicationSceneManifest</key>'));
    expect(plist, contains('<string>FlutterSceneDelegate</string>'));
    expect(appDelegate, contains('FlutterImplicitEngineDelegate'));
    expect(appDelegate, contains('engineBridge.pluginRegistry'));
    expect(appDelegate, isNot(contains('register(with: self)')));
  });
}
