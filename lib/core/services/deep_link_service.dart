import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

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
    // アプリ起動時のリンクを処理
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        _handleDeepLink(initialLink);
      }
    } catch (e) {
      debugPrint('初期リンク取得エラー: $e');
    }

    // アプリ実行中のリンクを監視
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
    debugPrint('Deep link received: $uri');

    // カスタムスキーム（worldtime://WorldTime/...）では最初のセグメントが
    // ホストになるため、パスに戻して https リンクと同じ形式に揃える
    var path = uri.path;
    if (uri.scheme == 'worldtime' && uri.host.isNotEmpty) {
      path = '/${uri.host}$path';
    }

    final navigator = navigatorKey?.currentState;

    if (navigator == null) {
      // 起動直後などNavigator構築前はリンクを保留し、構築後に処理する
      debugPrint('Navigator not available - queueing link');
      _pendingUri = uri;
      return;
    }

    // URLパスに基づいてナビゲーション
    if (path.startsWith('/WorldTime/Place/')) {
      // 地点詳細: /WorldTime/Place/Asia/Tokyo
      final timezone = path.replaceFirst('/WorldTime/Place/', '');
      _navigateToPlace(navigator, timezone);
    } else if (path == '/WorldTime/Now' || path == '/worldtime/now') {
      // 世界時計一覧（ホーム画面）
      _navigateToHome(navigator);
    } else if (path.startsWith('/WorldTime/Area/')) {
      // 地域別: /WorldTime/Area/Asia
      final area = path.replaceFirst('/WorldTime/Area/', '');
      _navigateToArea(navigator, area);
    } else if (path == '/WorldTime/ListOfCountries') {
      // 国一覧
      _navigateToCountries(navigator);
    } else {
      // デフォルト: ホーム
      _navigateToHome(navigator);
    }
  }

  void _navigateToHome(NavigatorState navigator) {
    // ホーム画面へ（スタックをクリア）
    navigator.popUntil((route) => route.isFirst);
  }

  void _navigateToPlace(NavigatorState navigator, String timezone) {
    // TODO: LocationDetailScreenへ遷移
    // 現時点ではタイムゾーン名をログ出力
    debugPrint('Navigate to place: $timezone');
    
    // 実装例:
    // navigator.push(MaterialPageRoute(
    //   builder: (context) => LocationDetailScreen(timezone: timezone),
    // ));
  }

  void _navigateToArea(NavigatorState navigator, String area) {
    // TODO: 地域別画面へ遷移
    debugPrint('Navigate to area: $area');
  }

  void _navigateToCountries(NavigatorState navigator) {
    // TODO: 国一覧画面へ遷移
    debugPrint('Navigate to countries');
  }

  /// クリーンアップ
  void dispose() {
    _linkSubscription?.cancel();
  }
}
