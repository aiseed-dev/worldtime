import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:worldtime/core/utils/text_scale_utils.dart';

/// 国別タイムゾーン時計（自己完結型Widget）
class CountryTimezoneClock extends StatefulWidget {
  final String timezoneName;
  final String displayName;
  final String comment;
  final bool hasDst;
  final bool isDst;

  const CountryTimezoneClock({
    super.key,
    required this.timezoneName,
    required this.displayName,
    this.comment = '',
    this.hasDst = false,
    this.isDst = false,
  });

  @override
  State<CountryTimezoneClock> createState() => _CountryTimezoneClockState();
}

class _CountryTimezoneClockState extends State<CountryTimezoneClock> {
  late tz.Location _location;
  Timer? _timer;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _initTimezone();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _initTimezone() {
    try {
      _location = tz.getLocation(widget.timezoneName);
      _isError = false;
    } catch (e) {
      _isError = true;
      debugPrint('Error loading timezone ${widget.timezoneName}: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isError) {
      return _buildErrorCard();
    }

    final now = tz.TZDateTime.now(_location);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextScaleUtils.clampedScaling(
      maxScaleFactor: 1.3,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 左側：タイムゾーン名とコメント
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // タイムゾーン名（日本語名を表示）
                    Text(
                      widget.displayName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  // コメント
                  if (widget.comment.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        widget.comment,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ),

                  // UTCオフセット
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            _formatOffset(now),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        // サマータイムアイコン
                        if (widget.hasDst) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.wb_sunny,
                            size: 16,
                            color: widget.isDst
                                ? (isDark
                                      ? Colors.amber[300]
                                      : Colors.orange[700])
                                : Colors.grey,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 右側：時刻表示（テキストスケーリングを無効化）
            TextScaleUtils.noScaling(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // 時刻
                  Text(
                    DateFormat('HH:mm:ss').format(now),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),

                  // 日付
                  Text(
                    DateFormat('yyyy-MM-dd').format(now),
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),

                  // 曜日
                  Text(
                    DateFormat('EEEE', 'ja').format(now),
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  /// UTCオフセットをフォーマット
  String _formatOffset(tz.TZDateTime dateTime) {
    final offset = dateTime.timeZoneOffset;
    final hours = offset.inHours;
    final minutes = offset.inMinutes.remainder(60).abs();

    final sign = hours >= 0 ? '+' : '';
    if (minutes == 0) {
      return 'UTC$sign$hours';
    }
    return 'UTC$sign$hours:${minutes.toString().padLeft(2, '0')}';
  }

  /// エラー時の表示
  Widget _buildErrorCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.timezoneName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'タイムゾーンの読み込みに失敗しました',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
