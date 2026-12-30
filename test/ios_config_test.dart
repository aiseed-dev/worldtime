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

  final project = File(
    'ios/Runner.xcodeproj/project.pbxproj',
  ).readAsStringSync();

  test('最低 iOS が Xcode 27 の対応範囲（15.0 以上）にある', () {
    final targets = RegExp(
      r'IPHONEOS_DEPLOYMENT_TARGET = ([\d.]+);',
    ).allMatches(project).map((m) => double.parse(m[1]!)).toList();
    expect(targets, isNotEmpty);
    expect(targets, everyElement(greaterThanOrEqualTo(15.0)));

    final podfile = File('ios/Podfile').readAsStringSync();
    final platform = RegExp(
      r"^platform :ios, '([\d.]+)'",
      multiLine: true,
    ).firstMatch(podfile);
    expect(platform, isNotNull, reason: 'Podfile の platform 指定');
    expect(double.parse(platform![1]!), greaterThanOrEqualTo(15.0));
  });

  test('アプリとウィジェットが同じ App Group を使う', () {
    const group = 'group.net.timej.worldtime';
    for (final path in [
      'ios/Runner/Runner.entitlements',
      'ios/WorldClockWidget/WorldClockWidget.entitlements',
    ]) {
      // com.apple.developer.application-groups は存在しないキーで、署名に失敗する
      expect(
        File(path).readAsStringSync(),
        matches(
          RegExp(
            '<key>com.apple.security.application-groups</key>\\s*'
            '<array>\\s*<string>$group</string>',
          ),
        ),
        reason: path,
      );
    }
    for (final path in [
      'ios/WorldClockWidget/WorldClockWidget.swift',
      'lib/features/widget/services/home_widget_service.dart',
    ]) {
      expect(File(path).readAsStringSync(), contains(group), reason: path);
    }
  });

  test('UserDefaults の使用理由を申告している', () {
    for (final path in [
      'ios/Runner/PrivacyInfo.xcprivacy',
      'ios/WorldClockWidget/PrivacyInfo.xcprivacy',
    ]) {
      final manifest = File(path).readAsStringSync();
      expect(
        manifest,
        contains('NSPrivacyAccessedAPICategoryUserDefaults'),
        reason: path,
      );
      expect(manifest, contains('1C8F.1'), reason: path);
    }
    expect(
      'PrivacyInfo.xcprivacy in Resources */,'.allMatches(project).length,
      2,
      reason: 'アプリとウィジェットの両方に含める',
    );
  });
}
