// FavoriteService の回帰テスト
//
// 修正したバグの再発防止:
// - 削除アンドゥ時に favoriteIds ゲッターの内部リスト共有が原因で
//   reorderFavorites() が全お気に入りを消してしまう

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';

FavoriteData _makeFavorite(String id, String name) => FavoriteData(
      id: id,
      name: name,
      timezone: id,
      latitude: 0,
      longitude: 0,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final tokyo = _makeFavorite('Asia/Tokyo', '東京');
    final la = _makeFavorite('America/Los_Angeles', 'ロサンゼルス');
    final ny = _makeFavorite('America/New_York', 'ニューヨーク');

    SharedPreferences.setMockInitialValues({
      'favorites': jsonEncode({
        tokyo.id: tokyo.toJson(),
        la.id: la.toJson(),
        ny.id: ny.toJson(),
      }),
      'favorite_ids': [tokyo.id, la.id, ny.id],
    });

    await FavoriteService.instance.initialize();
  });

  test('削除 → アンドゥでお気に入りが全消えしない', () {
    final service = FavoriteService.instance;
    expect(service.favorites.length, 3);

    // 削除
    final deleted = service.getFavorite('America/Los_Angeles')!;
    expect(service.deleteFavorite(deleted.id), isTrue);
    expect(service.favorites.length, 2);

    // アンドゥ（edit_favorites_screen.dart と同じ手順）
    service.addToFavorites(deleted);
    final ids = List.of(service.favoriteIds);
    ids.remove(deleted.id);
    ids.insert(1, deleted.id);
    service.reorderFavorites(ids);

    expect(service.favorites.length, 3);
    expect(service.favoriteIds,
        ['Asia/Tokyo', 'America/Los_Angeles', 'America/New_York']);
  });

  test('favoriteIds ゲッター経由で内部状態を破壊できない', () {
    final service = FavoriteService.instance;
    final before = List.of(service.favoriteIds);

    // ゲッターが返すリストを reorderFavorites に渡しても消えない
    // （以前は内部リストそのものを返していたため clear() で全消失した）
    service.reorderFavorites(service.favoriteIds);
    expect(service.favoriteIds, before);
  });

  test('基準地点（先頭）は削除できない', () {
    final service = FavoriteService.instance;
    expect(service.deleteFavorite(service.favoriteIds.first), isFalse);
    expect(service.favorites.length, 3);
  });
}
