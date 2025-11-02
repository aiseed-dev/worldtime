import 'package:flutter/material.dart';
import '../widgets/favorite_clock_list_widget.dart';
import '../screens/edit_favorites_screen.dart';


class WorldClockScreen extends StatelessWidget {
  const WorldClockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '世界時計',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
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
        // 右上：ハンバーガーメニューのみ
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu, size: 28),
            onSelected: (value) {
              switch (value) {
                case 'settings':
                // 設定画面に遷移
                  break;
                case 'about':
                // アプリについて画面に遷移
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'settings',
                child: Text('設定'),
              ),
              const PopupMenuItem<String>(
                value: 'about',
                child: Text('アプリについて'),
              ),
            ],
          ),
        ],
      ),
      body: FavoriteClockListWidget(),
    );
  }
}