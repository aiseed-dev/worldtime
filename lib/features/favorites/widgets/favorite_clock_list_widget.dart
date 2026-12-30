import 'package:flutter/material.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/features/location/screens/location_detail_screen.dart';
import 'package:worldtime/main.dart';
import 'package:worldtime/features/clock/widgets/clock_face_widget.dart';
import 'package:worldtime/features/clock/widgets/time_difference_widget.dart';
import 'package:worldtime/features/clock/widgets/timezone_info_widget.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/core/services/settings_service.dart';

class FavoriteClockListWidget extends StatefulWidget {
  const FavoriteClockListWidget({super.key});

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // FavoriteServiceから直接取得（同期処理）
    final favorites = FavoriteService.instance.favorites;

    if (favorites.isEmpty) {
      return Center(
        child: Text(
          'お気に入りがありません',
          style: TextStyle(color: isDark ? Colors.white70 : Colors.grey[600]),
        ),
      );
    }

    final baseLocation = favorites[0];

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final location = favorites[index];
        return _ClockListItem(
          // 並べ替え時にStateが別都市に使い回されないようキーを付与
          key: ValueKey(location.id),
          location: location,
          baseLocation: baseLocation,
          onReturn: () => setState(() {}),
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () async {
        // ← async 追加
        await Navigator.push(
          // ← await 追加
          context,
          MaterialPageRoute(
            builder: (context) => LocationDetailScreen(location: location),
          ),
        );
        onReturn?.call(); // ← 追加
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        // 設定（時計の種類・秒表示）で時計の幅が変わるので、設定変更でも組み直す
        child: ListenableBuilder(
          listenable: SettingsService.instance,
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) {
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
                  style: _cityNameStyle(isDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
              // タイムゾーン情報（UTCオフセット、昼夜、DST）
              final timezoneInfo = TimezoneInfoWidget(
                timezone: location.timezone,
              );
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
                          const SizedBox(height: 4),
                          cityName,
                          const SizedBox(height: 6),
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
                  const SizedBox(height: 4),
                  cityName,
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: timezoneInfo),
                      const SizedBox(width: _clockGap),
                      clock,
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// 都市名と時計の間の最小の間隔
const double _clockGap = 12;

/// 一覧カードの都市名のスタイル（デザイン規則: 28px / w500）
TextStyle _cityNameStyle(bool isDark) => TextStyle(
  color: isDark ? Colors.white : Colors.black,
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
    text: TextSpan(text: name, style: _cityNameStyle(false)),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.noScaling,
    maxLines: 1,
  )..layout();
  final nameWidth = painter.width;
  painter.dispose();
  return nameWidth <= maxWidth - clockWidth - _clockGap;
}
