// lib/screens/edit_favorites_screen.dart
import 'package:flutter/material.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';

/// お気に入り編集画面
class EditFavoritesScreen extends StatefulWidget {
  const EditFavoritesScreen({super.key});

  @override
  State<EditFavoritesScreen> createState() => _EditFavoritesScreenState();
}

class _EditFavoritesScreenState extends State<EditFavoritesScreen> {
  late List<FavoriteData> _favorites;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    // 同期処理で取得
    _favorites = FavoriteService.instance.favorites;
  }

  Future<void> _deleteFavorite(FavoriteData favorite) async {
    // 基準地点かチェック
    if (FavoriteService.instance.isBaseFavorite(favorite.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('基準地点は削除できません'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final deletedIndex = _favorites.indexOf(favorite);

    setState(() {
      FavoriteService.instance.deleteFavorite(favorite.id);
      _loadFavorites();
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${favorite.name} を削除しました'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: '元に戻す',
          onPressed: () {
            setState(() {
              FavoriteService.instance.addToFavorites(favorite);
              // 元の位置に戻すために順序を再構築
              final ids = List.of(FavoriteService.instance.favoriteIds);
              if (deletedIndex < ids.length) {
                ids.remove(favorite.id);
                ids.insert(deletedIndex, favorite.id);
                FavoriteService.instance.reorderFavorites(ids);
              }
              _loadFavorites();
            });
          },
        ),
      ),
    );
  }
  void _reorderFavorites(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _favorites.removeAt(oldIndex);
      _favorites.insert(newIndex, item);

      // すべてのお気に入りの順序を更新
      final orderedIds = _favorites.map((f) => f.id).toList();
      FavoriteService.instance.reorderFavorites(orderedIds);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('お気に入り編集'),
      ),
      body: _favorites.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.star_border, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('お気に入りがありません'),
          ],
        ),
      )
       : ReorderableListView.builder(
        buildDefaultDragHandles: false,
        padding: const EdgeInsets.all(8),
        itemCount: _favorites.length,
        onReorder: _reorderFavorites,
        itemBuilder: (context, index) {
          final favorite = _favorites[index];
          final isBase = FavoriteService.instance.isBaseFavorite(favorite.id);

          final card = Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              leading: ReorderableDragStartListener(
                index: index,
                child: const Icon(
                  Icons.drag_handle,
                  size: 32.0,
                ),
              ),
              title: TextScaleUtils.clampedScaling(
                maxScaleFactor: 1.1,
                child: Text(
                  favorite.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              subtitle: TextScaleUtils.clampedScaling(
                maxScaleFactor: 1.1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (favorite.address != null)
                      Text(
                        favorite.address!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    Text(
                      favorite.timezone,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

          // 基準地点はスワイプ削除不可
          if (isBase) {
            return Container(key: ValueKey(favorite.id), child: card);
          }

          return Dismissible(
            key: ValueKey(favorite.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.delete, color: Colors.white, size: 28),
            ),
            onDismissed: (_) => _deleteFavorite(favorite),
            child: card,
          );
        },
      ),
    );
  }
}