import 'package:flutter/material.dart';

/// テキストスケーリングを制御するユーティリティ
///
/// iPhoneやAndroidのテキストサイズ設定（アクセシビリティ設定）に対する
/// 対応を統一的に管理するためのヘルパー関数を提供します。
class TextScaleUtils {
  /// テキストスケーリングを完全に無効化
  ///
  /// 時計の文字など、デザインの一部として固定サイズが必要な要素に使用します。
  /// Google ClockやApple Clockも同様のアプローチを採用しています。
  ///
  /// 使用例:
  /// ```dart
  /// TextScaleUtils.noScaling(
  ///   child: Text('12:34', style: TextStyle(fontSize: 48)),
  /// )
  /// ```
  static Widget noScaling({required Widget child}) {
    return MediaQuery.withNoTextScaling(child: child);
  }

  /// テキストスケーリングを制限（最大値を設定）
  ///
  /// ユーザーのアクセシビリティ設定を尊重しつつ、
  /// レイアウト崩れを防ぐために最大倍率を制限します。
  ///
  /// [maxScaleFactor]: 最大スケール倍率（デフォルト: 1.3）
  ///
  /// 使用例:
  /// ```dart
  /// TextScaleUtils.clampedScaling(
  ///   maxScaleFactor: 1.5,
  ///   child: Text('設定'),
  /// )
  /// ```
  static Widget clampedScaling({
    required Widget child,
    double maxScaleFactor = 1.3,
  }) {
    return Builder(
      builder: (context) {
        final mediaQuery = MediaQuery.of(context);
        final currentScale = mediaQuery.textScaler.scale(1.0);
        final clampedScale = currentScale.clamp(1.0, maxScaleFactor);

        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(clampedScale),
          ),
          child: child,
        );
      },
    );
  }

  /// 現在のテキストスケール倍率を取得
  static double getTextScaleFactor(BuildContext context) {
    return MediaQuery.textScalerOf(context).scale(1.0);
  }

  /// テキストスケーリングが有効かどうかを判定
  static bool isTextScalingEnabled(BuildContext context) {
    return getTextScaleFactor(context) > 1.0;
  }
}
