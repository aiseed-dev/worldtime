import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:worldtime/shared/services/tts_service.dart';
import 'package:worldtime/shared/widgets/adaptive_controls.dart';

/// 読み上げボタン。設定で読み上げが無効のときは何も出さない。
class SpeakButton extends StatelessWidget {
  /// 押したときの処理（読み上げ中なら止める処理も含む）
  final VoidCallback onPressed;
  final String tooltip;

  const SpeakButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final tts = TtsService.instance;
    return ListenableBuilder(
      listenable: tts,
      builder: (context, _) {
        if (!tts.isEnabled) return const SizedBox.shrink();
        final speaking = tts.isSpeaking;
        return IconButton(
          icon: Icon(
            isCupertino(context)
                ? (speaking
                      ? CupertinoIcons.speaker_2_fill
                      : CupertinoIcons.speaker_2)
                : (speaking ? Icons.volume_up : Icons.volume_up_outlined),
          ),
          tooltip: speaking ? '読み上げを止める' : tooltip,
          onPressed: onPressed,
        );
      },
    );
  }
}
