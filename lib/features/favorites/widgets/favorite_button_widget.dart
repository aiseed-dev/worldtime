import 'package:flutter/material.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/features/location/services/location_service.dart';
import 'package:worldtime/main.dart';


/// お気に入りボタン（自己完結型）
class FavoriteButtonWidget extends StatefulWidget {
  final String locationId;
  final FavoriteData? favoriteData;
  final Color? activeColor;
  final Color? inactiveColor;
  final double iconSize;

  const FavoriteButtonWidget({
    super.key,
    required this.locationId,
    this.favoriteData,
    this.activeColor,
    this.inactiveColor,
    this.iconSize = 24,
  });

  @override
  State<FavoriteButtonWidget> createState() => _FavoriteButtonWidgetState();
}

class _FavoriteButtonWidgetState extends State<FavoriteButtonWidget>
    with RouteAware {

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // RouteObserverに登録
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() {
    // 他の画面から戻ってきた時に呼ばれる
    if (mounted) {
      setState(() {});
    }
  }

  bool get _isFavorite {
    return FavoriteService.instance.isFavorite(widget.locationId);
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      // 削除前に基準地点かチェック
      if (FavoriteService.instance.isBaseFavorite(widget.locationId)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('基準地点は削除できません'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      // お気に入りから削除
      FavoriteService.instance.deleteFavorite(widget.locationId);

      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('お気に入りから削除しました'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } else {
      // お気に入りに追加
      try {
        if (widget.favoriteData != null){
          FavoriteService.instance.addToFavorites(widget.favoriteData!);
        }else {
          final locationData = await LocationService.instance.getLocationData(
              widget.locationId);
          final favoriteData = FavoriteData.fromLocationDataObject(
              locationData);
          FavoriteService.instance.addToFavorites(favoriteData);
        }

        if (mounted) {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('お気に入りに追加しました'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('エラー: $e'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        _isFavorite ? Icons.star : Icons.star_border,
        color: _isFavorite ? Colors.amber : null,
      ),
      onPressed: _toggleFavorite,
      tooltip: _isFavorite ? 'お気に入りから削除' : 'お気に入りに追加',
    );
  }
}