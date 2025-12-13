import 'package:flutter/material.dart';
import '../widgets/favorite_clock_list_widget.dart';
import '../screens/edit_favorites_screen.dart';
import '../screens/about_screen.dart';
import '../utils/text_scale_utils.dart';

class WorldClockScreen extends StatelessWidget {
  const WorldClockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextScaleUtils.clampedScaling(
          maxScaleFactor: 1.2,
          child: const Text(
            '世界時計',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
        ),
        // 左上：編集ボタン
        leading: IconButton(
          icon: const Icon(Icons.edit_outlined),
          onPressed: () async {
            if (!context.mounted) return;

            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EditFavoritesScreen(),
              ),
            );
          },
        ),
        // 右上：ハンバーガーメニュー
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, size: 28), // 情報アイコン（例）
            onPressed: () async {
              if (!context.mounted) return;

              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: FavoriteClockListWidget(),
    );
  }
}
