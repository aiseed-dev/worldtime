import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/location/screens/location_detail_screen.dart';
import 'package:worldtime/features/location/services/location_service.dart';

/// 都市ページのパス。Location が今の形、Place は旧サイトの形（ID は同じ）。
/// AndroidManifest.xml の pathPrefix と、サイトに置く
/// apple-app-site-association の components もこの 2 つに合わせる
const _cityPathPrefixes = ['/WorldTime/Location/', '/WorldTime/Place/'];

/// 地点 ID（Asia/Tokyo、America/Indiana/Knox など）の形。
/// アセットのパスに使うので、「..」などを通さない
final _locationIdPattern = RegExp(
  r'^[A-Za-z][A-Za-z_]*(/[A-Za-z0-9][A-Za-z0-9_+-]*){1,2}$',
);

/// リンクが指す都市の地点 ID を返す。都市ページのリンクでなければ null
@visibleForTesting
String? cityIdFromLink(Uri uri) {
  // カスタムスキーム（worldtime://WorldTime/...）では最初のセグメントが
  // ホストになるため、パスに戻して https リンクと同じ形式に揃える
  var path = uri.path;
  if (uri.scheme == 'worldtime' && uri.host.isNotEmpty) {
    path = '/${uri.host}$path';
  }
  for (final prefix in _cityPathPrefixes) {
    // カスタムスキームのホストは小文字になるため、大文字・小文字を区別しない
    if (!path.toLowerCase().startsWith(prefix.toLowerCase())) continue;
    var id = path.substring(prefix.length);
    if (id.endsWith('/')) id = id.substring(0, id.length - 1);
    return _locationIdPattern.hasMatch(id) ? id : null;
  }
  return null;
}

/// サイトの都市ページの URL
@visibleForTesting
Uri cityWebPage(String locationId) =>
    Uri.https('time-j.net', '/WorldTime/Location/$locationId');

/// ディープリンク処理サービス
class DeepLinkService {
  static final DeepLinkService instance = DeepLinkService._();
  DeepLinkService._();

  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  /// ナビゲーターキー（main.dartから設定）
  GlobalKey<NavigatorState>? navigatorKey;

  /// Navigator準備前に届いたリンク（起動後に処理する）
  Uri? _pendingUri;

  /// 初期化
  Future<void> initialize() async {
    // uriLinkStream には起動時のリンクも流れる。getInitialLink も使うと
    // 同じリンクを 2 回処理して画面が二重に開くので、ストリームだけを使う
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleDeepLink,
      onError: (err) {
        debugPrint('リンクストリームエラー: $err');
      },
    );
  }

  /// Navigator準備後に保留中のリンクを処理（初回フレーム後に呼ぶ）
  void processPendingLink() {
    final pending = _pendingUri;
    if (pending != null) {
      _pendingUri = null;
      _handleDeepLink(pending);
    }
  }

  /// リンクを処理
  void _handleDeepLink(Uri uri) {
    final navigator = navigatorKey?.currentState;
    if (navigator == null) {
      // 起動直後などNavigator構築前はリンクを保留し、構築後に処理する
      _pendingUri = uri;
      return;
    }

    final cityId = cityIdFromLink(uri);
    if (cityId != null) {
      unawaited(_openCity(cityId));
    } else {
      // 都市以外のリンクはホーム画面へ（スタックをクリア）
      navigator.popUntil((route) => route.isFirst);
    }
  }

  /// 都市の詳細画面を開く
  ///
  /// サイトにはアプリに無い都市もある（America/Nipigon など）。別の都市を
  /// 代わりに出すと誤解を招くので、サイトのページをアプリの中に出す
  Future<void> _openCity(String cityId) async {
    final FavoriteData city;
    try {
      city = FavoriteData.fromLocationDataObject(
        await LocationService.instance.getLocationData(cityId),
      );
    } catch (e) {
      debugPrint('リンクの都市がアプリに無いためサイトを表示: $cityId ($e)');
      await _openWebPage(cityWebPage(cityId));
      return;
    }

    // 読み込みを待つ間に Navigator が作り直されることがあるので取り直す
    unawaited(
      navigatorKey?.currentState?.push(
        MaterialPageRoute(
          builder: (context) => LocationDetailScreen(location: city),
        ),
      ),
    );
  }

  Future<void> _openWebPage(Uri url) async {
    try {
      // 必ず inAppWebView で開く。externalApplication や inAppBrowserView
      // （Custom Tabs）は Android がリンクの受け手を探すため、このアプリに
      // 戻ってきて無限に繰り返す
      await launchUrl(url, mode: LaunchMode.inAppWebView);
    } catch (e) {
      debugPrint('サイトのページを開けません: $url ($e)');
    }
  }

  /// クリーンアップ
  void dispose() {
    _linkSubscription?.cancel();
  }
}
