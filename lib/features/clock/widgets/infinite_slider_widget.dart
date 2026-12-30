import 'package:flutter/material.dart';
import 'dart:async';

/// スワイプで矢印が動く時刻選択Widget
class InfiniteSliderWidget extends StatefulWidget {
  final Function(double offsetPixels) onOffsetChanged;
  final double height;

  const InfiniteSliderWidget({
    super.key,
    required this.onOffsetChanged,
    this.height = 60,
  });

  @override
  State<InfiniteSliderWidget> createState() => _InfiniteSliderWidgetState();
}

class _InfiniteSliderWidgetState extends State<InfiniteSliderWidget> {
  double _currentDelta = 0;
  double _currentOffset = 0;
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _currentDelta += details.delta.dx;
      _currentOffset += details.delta.dx;
    });

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 100), () {
      _notifyOffset();
    });
  }

  void _onPanEnd(DragEndDetails details) {
    _notifyOffset();
  }

  void _notifyOffset() {
    if (!mounted) return;
    widget.onOffsetChanged(_currentDelta);
    _currentDelta = 0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Container(
        height: widget.height,
        color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFE8E8E8),
        child: Stack(
          children: [
            // 矢印を描画
            // （端の矢印が枠の外へはみ出さないように切り取る）
            ClipRect(
              child: CustomPaint(
                size: Size(double.infinity, widget.height),
                painter: _ArrowMarkerPainter(
                  offset: _currentOffset,
                  isDark: isDark,
                ),
              ),
            ),

            // 中央のインジケーター
            Center(
              child: Container(
                width: 3,
                height: widget.height,
                decoration: BoxDecoration(
                  color: const Color(0xFF007AFF),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF007AFF).withOpacity(0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),

            // 下部のハンドル
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white70 : Colors.black45,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),

            // ヒントテキスト
            Positioned(
              top: 6,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  '左右にスライドして時刻を変更',
                  style: TextStyle(
                    color: isDark ? Colors.white38 : Colors.black38,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 矢印マーカーを描画するPainter（全て同じサイズ）
class _ArrowMarkerPainter extends CustomPainter {
  final double offset;
  final bool isDark;

  _ArrowMarkerPainter({
    required this.offset,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? Colors.white30 : Colors.black26
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final arrowSpacing = 30.0;

    // offsetに基づいて最初の矢印位置を計算
    final startOffset = offset % arrowSpacing;

    // 画面全体に矢印を描画
    for (double x = startOffset; x <= size.width + arrowSpacing; x += arrowSpacing) {
      _drawRightArrow(canvas, paint, x, size.height - 18);
    }
  }

  /// 右向き矢印 > を描画（全て同じサイズ）
  void _drawRightArrow(Canvas canvas, Paint paint, double x, double y) {
    final path = Path()
      ..moveTo(x, y - 6)
      ..lineTo(x + 6, y)
      ..lineTo(x, y + 6);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ArrowMarkerPainter oldDelegate) {
    return offset != oldDelegate.offset || isDark != oldDelegate.isDark;
  }
}