import 'package:flutter/material.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/features/location/screens/location_detail_screen.dart';
import 'package:worldtime/main.dart';
import 'package:worldtime/features/clock/widgets/clock_face_widget.dart';
import 'package:worldtime/features/clock/widgets/time_difference_widget.dart';
import 'package:worldtime/features/clock/widgets/timezone_info_widget.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/core/constants/layout_breakpoints.dart';
import 'package:worldtime/core/services/settings_service.dart';
import 'package:worldtime/shared/widgets/sky_background.dart';

class FavoriteClockListWidget extends StatefulWidget {
  /// 一覧の上に置いて、いっしょにスクロールする部分（画面の見出し）
  final List<Widget> headerSlivers;

  const FavoriteClockListWidget({super.key, this.headerSlivers = const []});

  @override
  State<FavoriteClockListWidget> createState() =>
      FavoriteClockListWidgetState();
}

class FavoriteClockListWidgetState extends State<FavoriteClockListWidget>
    with RouteAware {
  @override
  void initState() {
    super.initState();
    // 別のタブ（主要都市・国別情報）での変更も反映する。
    // タブは IndexedStack で残るので、切り替えだけでは組み直されない
    FavoriteService.instance.addListener(_onFavoritesChanged);
  }

  void _onFavoritesChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // RouteObserverに登録
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
  }

  @override
  void dispose() {
    FavoriteService.instance.removeListener(_onFavoritesChanged);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // 他の画面から戻ってきた時に呼ばれる ★
    if (mounted && FavoriteService.instance.hasChanges()) {
      setState(() {});
      FavoriteService.instance.resetChanges();
    }
  }

  @override
  Widget build(BuildContext context) {
    // FavoriteServiceから直接取得（同期処理）
    final favorites = FavoriteService.instance.favorites;

    return LayoutBuilder(
      builder: (context, constraints) {
        // 広い画面では 2 列、それより狭ければ最大幅で中央寄せ（ui-design-rules参照）
        final width = constraints.maxWidth;
        final columns = width >= kBreakpointWide ? 2 : 1;
        final maxWidth = kContentMaxWidth * columns;
        final side = width > maxWidth ? (width - maxWidth) / 2 : 0.0;

        return CustomScrollView(
          slivers: [
            ...widget.headerSlivers,
            if (favorites.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    'お気に入りがありません',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side + 11, 4, side + 11, 16),
                sliver: SliverList.builder(
                  itemCount: (favorites.length / columns).ceil(),
                  itemBuilder: (context, row) {
                    final items = [
                      for (var c = 0; c < columns; c++)
                        if (row * columns + c < favorites.length)
                          _ClockListItem(
                            // 並べ替え時にStateが別都市に使い回されないようキーを付与
                            key: ValueKey(favorites[row * columns + c].id),
                            location: favorites[row * columns + c],
                            baseLocation: favorites[0],
                            onReturn: () => setState(() {}),
                          )
                        else
                          const SizedBox.shrink(),
                    ];
                    if (columns == 1) return items.single;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final item in items) Expanded(child: item),
                      ],
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// リストアイテムWidget（レイアウトのみ）
class _ClockListItem extends StatelessWidget {
  final FavoriteData location;
  final FavoriteData baseLocation;
  final VoidCallback? onReturn;

  const _ClockListItem({
    super.key,
    required this.location,
    required this.baseLocation,
    this.onReturn,
  });

  Future<void> _openDetail(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LocationDetailScreen(location: location),
      ),
    );
    onReturn?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: SkyBackground(
        latitude: location.latitude,
        longitude: location.longitude,
        onTap: () => _openDetail(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          // 設定（時計の種類・秒表示）で時計の幅が変わるので、設定変更でも組み直す
          child: ListenableBuilder(
            listenable: SettingsService.instance,
            builder: (context, _) => LayoutBuilder(builder: _buildContent),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, BoxConstraints constraints) {
    final timeDifference = TimeDifferenceWidget(
      localTimezone: location.timezone,
      baseTimezone: baseLocation.timezone,
      locationID: location.id,
      baseLocationID: baseLocation.id,
    );
    // 都市名（固定サイズ）
    final cityName = TextScaleUtils.noScaling(
      child: Text(
        location.name,
        style: _cityNameStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    // タイムゾーン情報（UTCオフセット、夏時間）
    final timezoneInfo = TimezoneInfoWidget(timezone: location.timezone);
    // 時計表示（スケーリング無効）
    final clock = TextScaleUtils.noScaling(
      child: ClockFaceWidget(timezone: location.timezone),
    );

    if (cityNameFitsBesideClock(
      name: location.name,
      maxWidth: constraints.maxWidth,
      clockWidth: ClockFaceWidget.layoutWidth(),
    )) {
      // 横並び: 左に都市情報、右に時計
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                timeDifference,
                const SizedBox(height: 2),
                cityName,
                const SizedBox(height: 2),
                timezoneInfo,
              ],
            ),
          ),
          const SizedBox(width: _clockGap),
          clock,
        ],
      );
    }

    // 都市名が時計の横に収まらないときは、都市名を 1 行使って全幅で出す
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        timeDifference,
        const SizedBox(height: 2),
        cityName,
        Row(
          children: [
            Expanded(child: timezoneInfo),
            const SizedBox(width: _clockGap),
            clock,
          ],
        ),
      ],
    );
  }
}

/// 都市名と時計の間の最小の間隔
const double _clockGap = 12;

/// 一覧カードの都市名のスタイル（デザイン規則: 28px / w500）
const TextStyle _cityNameStyle = TextStyle(
  color: Colors.white,
  fontSize: 28,
  fontWeight: FontWeight.w500,
);

/// 都市名を省略せずに時計の横へ並べられるか
@visibleForTesting
bool cityNameFitsBesideClock({
  required String name,
  required double maxWidth,
  required double clockWidth,
}) {
  final painter = TextPainter(
    text: TextSpan(text: name, style: _cityNameStyle),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.noScaling,
    maxLines: 1,
  )..layout();
  final nameWidth = painter.width;
  painter.dispose();
  return nameWidth <= maxWidth - clockWidth - _clockGap;
}
