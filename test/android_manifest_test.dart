import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 公開用のビルドに入るのは main の設定だけ。開発用にだけ書くと、
/// 開発中は動くのに公開版で動かない。
void main() {
  final main = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();

  test('予約した通知を受け取る receiver が main にある', () {
    const package = 'com.dexterous.flutterlocalnotifications';
    expect(main, contains('$package.ScheduledNotificationReceiver'));
    expect(main, contains('$package.ScheduledNotificationBootReceiver'));
    expect(main, contains('android.permission.RECEIVE_BOOT_COMPLETED'));
    expect(main, contains('android.permission.POST_NOTIFICATIONS'));
  });

  test('正確なアラームの権限を使わない（Google Play が用途を制限）', () {
    expect(main, isNot(contains('android.permission.SCHEDULE_EXACT_ALARM')));
    expect(main, isNot(contains('android.permission.USE_EXACT_ALARM')));
  });

  test('開発用の設定に receiver や権限を足していない', () {
    for (final type in ['debug', 'profile']) {
      final manifest = File(
        'android/app/src/$type/AndroidManifest.xml',
      ).readAsStringSync();
      expect(manifest, isNot(contains('<receiver')), reason: type);
      expect(
        'uses-permission'.allMatches(manifest).length,
        1,
        reason: '$type は INTERNET だけ',
      );
    }
  });
}
