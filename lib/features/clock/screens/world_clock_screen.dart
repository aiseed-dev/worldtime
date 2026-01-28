import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/features/favorites/widgets/favorite_clock_list_widget.dart';
import 'package:worldtime/features/favorites/screens/edit_favorites_screen.dart';
import 'package:worldtime/features/settings/screens/about_screen.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/shared/services/tts_service.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';

class WorldClockScreen extends StatefulWidget {
  const WorldClockScreen({super.key});

  @override
  State<WorldClockScreen> createState() => _WorldClockScreenState();
}

class _WorldClockScreenState extends State<WorldClockScreen> {
  final TtsService _ttsService = TtsService.instance;

  @override
  void initState() {
    super.initState();
    _ttsService.addListener(_onTtsStateChanged);
  }

  @override
  void dispose() {
    _ttsService.removeListener(_onTtsStateChanged);
    super.dispose();
  }

  void _onTtsStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// 全てのお気に入りを読み上げ
  Future<void> _speakAllFavorites() async {
    if (!_ttsService.isEnabled) {
      return;
    }

    // 読み上げ中なら停止
    if (_ttsService.isSpeaking) {
      await _ttsService.stop();
      return;
    }

    final favorites = FavoriteService.instance.favorites;
    if (favorites.isEmpty) {
      await _ttsService.speak('お気に入りがありません');
      return;
    }

    // 各地点の情報を読み上げテキストに変換
    final List<String> speechTexts = [];
    final now = DateTime.now();

    for (final favorite in favorites) {
      try {
        final location = tz.getLocation(favorite.timezone);
        final localTime = tz.TZDateTime.from(now, location);
        final timeText = TtsService.formatTimeForSpeech(
          localTime.hour,
          localTime.minute,
        );
        speechTexts.add('${favorite.name}、$timeText');
      } catch (e) {
        speechTexts.add(favorite.name);
      }
    }

    await _ttsService.speakList(speechTexts);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: _speakAllFavorites,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextScaleUtils.clampedScaling(
                maxScaleFactor: 1.2,
                child: const Text(
                  '世界時計',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ),
              // TTS 有効時にスピーカーアイコンを表示
              if (_ttsService.isEnabled) ...[
                const SizedBox(width: 8),
                Icon(
                  _ttsService.isSpeaking ? Icons.volume_up : Icons.volume_up_outlined,
                  size: 24,
                  color: _ttsService.isSpeaking
                      ? Colors.blue
                      : (isDark ? Colors.white70 : Colors.grey[600]),
                ),
              ],
            ],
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
        // 右上：情報ボタン
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, size: 28),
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
      body: const FavoriteClockListWidget(),
    );
  }
}
