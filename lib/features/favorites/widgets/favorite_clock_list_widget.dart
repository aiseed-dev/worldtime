import 'package:flutter/material.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/features/location/screens/location_detail_screen.dart';
import 'package:worldtime/main.dart';
import 'package:worldtime/features/clock/widgets/clock_face_widget.dart';
import 'package:worldtime/features/clock/widgets/time_difference_widget.dart';
import 'package:worldtime/features/clock/widgets/timezone_info_widget.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';

class FavoriteClockListWidget extends StatefulWidget {
  const FavoriteClockListWidget({super.key});

  @override
  State<FavoriteClockListWidget> createState() =>
      FavoriteClockListWidgetState();
}

class FavoriteClockListWidgetState extends State<FavoriteClockListWidget>
    with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // RouteObserverに登録
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
  }

  @override
  void dispose() {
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
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 左側: 時計情報
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 基準都市との時差
                      TimeDifferenceWidget(
                        localTimezone: location.timezone,
                        baseTimezone: baseLocation.timezone,
                        locationID: location.id,
                        baseLocationID: baseLocation.id,
                      ),
                      const SizedBox(height: 4),
                      // 都市名（固定サイズ）
                      TextScaleUtils.noScaling(
                        child: Text(
                          location.name,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // タイムゾーン情報（UTCオフセット、昼夜、DST）
                      TimezoneInfoWidget(timezone: location.timezone),
                    ],
                  ),
                ),
                // 右側: 時計表示（スケーリング無効）
                TextScaleUtils.noScaling(
                  child: ClockFaceWidget(timezone: location.timezone),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
