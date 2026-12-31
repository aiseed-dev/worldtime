import 'package:flutter/material.dart';
import 'package:worldtime/core/services/timezone_notes_service.dart';

/// 見出しと説明を並べたカード（変更の経緯、国の制度）
class TimezoneNotesCard extends StatelessWidget {
  final List<TimezoneNote> notes;

  /// 出典など、カードの最後に小さく書く文
  final String footer;

  const TimezoneNotesCard({
    super.key,
    required this.notes,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, note) in notes.indexed) ...[
              if (i > 0) const SizedBox(height: 16),
              Text(
                note.title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                note.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              footer,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
