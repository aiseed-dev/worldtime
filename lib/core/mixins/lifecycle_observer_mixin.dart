import 'dart:ui';
import 'package:flutter/material.dart';

/// アプリのライフサイクル変化を監視するMixin
mixin LifecycleObserverMixin<T extends StatefulWidget> on State<T> implements WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        onAppResumed();
        break;
      case AppLifecycleState.paused:
        onAppPaused();
        break;
      case AppLifecycleState.inactive:
        onAppInactive();
        break;
      case AppLifecycleState.detached:
        onAppDetached();
        break;
      case AppLifecycleState.hidden:
        onAppHidden();
        break;
    }
  }

  /// アプリが再開された時の処理（サブクラスでオーバーライド可能）
  void onAppResumed() {}

  /// アプリが一時停止された時の処理（サブクラスでオーバーライド可能）
  void onAppPaused() {}

  /// アプリが非アクティブになった時の処理（サブクラスでオーバーライド可能）
  void onAppInactive() {}

  /// アプリが終了された時の処理（サブクラスでオーバーライド可能）
  void onAppDetached() {}

  /// アプリが非表示になった時の処理（サブクラスでオーバーライド可能）
  void onAppHidden() {}

  // WidgetsBindingObserverの基本的な必須メソッド実装
  @override
  void didChangeAccessibilityFeatures() {}

  @override
  void didChangeLocales(List<Locale>? locales) {}

  @override
  void didChangeMetrics() {}

  @override
  void didChangePlatformBrightness() {}

  @override
  void didChangeTextScaleFactor() {}

  @override
  void didHaveMemoryPressure() {}

  @override
  Future<bool> didPopRoute() => Future<bool>.value(false);

  @override
  Future<bool> didPushRoute(String route) => Future<bool>.value(false);

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) => Future<bool>.value(false);

  // Flutter 3.13以降の新しいメソッドは、noSuchMethodで処理
  @override
  dynamic noSuchMethod(Invocation invocation) {
    // 新しいメソッド（didChangeViewFocus, didRequestAppExit, handleStartBackGesture等）を
    // noSuchMethodで処理することで、古いFlutterバージョンでも動作する
    if (invocation.memberName == #didChangeViewFocus) {
      return null;
    }
    if (invocation.memberName == #didRequestAppExit) {
      return Future<AppExitResponse>.value(AppExitResponse.exit);
    }
    if (invocation.memberName == #handleStartBackGesture) {
      return false;
    }
    if (invocation.memberName == #handleCommitBackGesture) {
      return null;
    }
    if (invocation.memberName == #handleCancelBackGesture) {
      return null;
    }
    if (invocation.memberName == #handleUpdateBackGestureProgress) {
      return null;
    }
    return super.noSuchMethod(invocation);
  }
}