import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/shared/widgets/speak_button.dart';
import 'package:worldtime/features/favorites/widgets/favorite_clock_list_widget.dart';
import 'package:worldtime/features/favorites/screens/edit_favorites_screen.dart';
import 'package:worldtime/features/location/screens/location_search_screen.dart';
import 'package:worldtime/shared/widgets/adaptive_controls.dart';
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

  void _open(Widget screen, {bool modal = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen, fullscreenDialog: modal),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cupertino = isCupertino(context);

    final actions = [
      SpeakButton(onPressed: _speakAllFavorites, tooltip: 'すべての時刻を読み上げる'),
      IconButton(
        icon: Icon(cupertino ? CupertinoIcons.gear : Icons.settings_outlined),
        tooltip: '設定と情報',
        onPressed: () => _open(const AboutScreen()),
      ),
      IconButton(
        icon: Icon(cupertino ? CupertinoIcons.add : Icons.add),
        tooltip: '都市を追加',
        onPressed: () => _open(const LocationSearchScreen(), modal: true),
      ),
    ];

    return Scaffold(
      body: FavoriteClockListWidget(
        headerSlivers: [
          if (cupertino)
            CupertinoSliverNavigationBar(
              largeTitle: const Text('世界時計'),
              transitionBetweenRoutes: false,
              backgroundColor: Theme.of(
                context,
              ).scaffoldBackgroundColor.withValues(alpha: 0.9),
              border: null,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
              leading: CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                onPressed: () => _open(const EditFavoritesScreen()),
                child: const Text('編集'),
              ),
              trailing: IconButtonTheme(
                data: IconButtonThemeData(
                  style: IconButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
                // ナビゲーションバーは Material の外なので、押した反応のために敷く
                child: Material(
                  type: MaterialType.transparency,
                  child: Row(mainAxisSize: MainAxisSize.min, children: actions),
                ),
              ),
            )
          else
            SliverAppBar(
              pinned: true,
              title: TextScaleUtils.clampedScaling(
                maxScaleFactor: 1.2,
                child: const Text(
                  '世界時計',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: '並べ替えと削除',
                  onPressed: () => _open(const EditFavoritesScreen()),
                ),
                ...actions,
              ],
            ),
        ],
      ),
    );
  }
}
