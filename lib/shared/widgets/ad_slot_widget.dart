import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 広告スロット（プレースホルダー）
///
/// 広い画面レイアウトの空きスペースに配置する広告枠。
/// 現時点では実際の広告SDKは未接続で、以下の方針で表示する:
/// - デバッグビルド: 枠の位置が確認できるプレースホルダーを表示
/// - リリースビルド: 何も表示しない（サイズゼロ）
///
/// 本番接続時にやること:
/// - Web: AdSense（パブリッシャーID: ca-pub-xxxx）をindex.htmlに読み込み、
///   HtmlElementViewで広告ユニットを埋め込む
/// - Android/iOS: google_mobile_ads（AdMob）を導入し、
///   AndroidManifest/Info.plistにアプリIDを設定して
///   ここでBannerAd/MediumRectangleを返す
/// - 接続後はこのプレースホルダー実装を差し替えるだけで
///   呼び出し側（配置場所）の変更は不要
class AdSlotWidget extends StatelessWidget {
  /// 広告枠の高さ（デフォルトはミディアムレクタングル準拠の250）
  final double height;

  const AdSlotWidget({super.key, this.height = 250});

  @override
  Widget build(BuildContext context) {
    // 広告SDK未接続の間、リリースビルドでは何も表示しない
    // ストア用の画面を撮るときも、公開版と同じく表示しない
    // （--dart-define=STORE_SHOTS=true）
    if (!kDebugMode || const bool.fromEnvironment('STORE_SHOTS')) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: height,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: isDark ? Colors.white24 : Colors.black12,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.ad_units_outlined,
              size: 32,
              color: isDark ? Colors.white38 : Colors.black26,
            ),
            const SizedBox(height: 8),
            Text(
              '広告スペース（未接続）',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white38 : Colors.black26,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
