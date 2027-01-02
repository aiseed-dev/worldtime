import 'package:flutter/material.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';

/// 「AST UTC-04」のような時間帯の表示。
///
/// 同じ略称でも、夏時間のない地域の標準時間、夏時間、夏時間のある地域の
/// 標準時間があるので、3 つを色で見分ける。色が見えなくても
/// わかるように、読み上げには言葉を付ける。
class TimezoneLabel extends StatelessWidget {
  final String text;
  final ZoneTimeKind kind;
  final double fontSize;

  /// 空の色のカードに載せるか。昼の空の上では色の付いた文字が薄く見えるので、
  /// 文字の後ろだけ少し暗くする
  final bool onSky;

  /// 場所に余裕がある画面で、色に加えて「夏時間」「標準時間」と書くか
  final bool showName;

  const TimezoneLabel({
    super.key,
    required this.text,
    required this.kind,
    this.fontSize = 14,
    this.onSky = false,
    this.showName = false,
  });

  /// 空の上の文字の後ろに敷く色
  static const Color skyBacking = Color(0x59000000);

  /// 夏時間のない地域は、まわりの文字と同じ色（null）
  static Color? colorOf(ZoneTimeKind kind, {required bool onDark}) =>
      switch (kind) {
        ZoneTimeKind.standard => null,
        ZoneTimeKind.daylight =>
          onDark ? const Color(0xFFFFD86B) : const Color(0xFFA04600),
        ZoneTimeKind.standardWithDaylight =>
          onDark ? const Color(0xFF8BE0FF) : const Color(0xFF00707A),
      };

  /// 夏時間のない地域では、区別がいらないので何も付けない
  static String? nameOf(ZoneTimeKind kind) => switch (kind) {
    ZoneTimeKind.standard => null,
    ZoneTimeKind.daylight => '夏時間',
    ZoneTimeKind.standardWithDaylight => '標準時間',
  };

  /// 画面に出す文字（並べ方を決めるときに幅を測るのにも使う）
  String get displayText {
    final name = nameOf(kind);
    return name != null && showName ? '$text $name' : text;
  }

  /// 色を除いた文字の形
  TextStyle get textStyle =>
      TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color =
        colorOf(kind, onDark: onSky || theme.brightness == Brightness.dark) ??
        (onSky ? Colors.white : theme.colorScheme.onSurfaceVariant);
    final name = nameOf(kind);
    final label = Text(
      displayText,
      semanticsLabel: name == null ? text : '$text、$name',
      style: textStyle.copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (!onSky || kind == ZoneTimeKind.standard) return label;
    // 上の都市名と左端がそろうように、外側へはみ出して敷く
    return CustomPaint(painter: const _BackingPainter(), child: label);
  }
}

class _BackingPainter extends CustomPainter {
  const _BackingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const EdgeInsets.symmetric(
          horizontal: 6,
          vertical: 1,
        ).inflateRect(Offset.zero & size),
        const Radius.circular(6),
      ),
      Paint()..color = TimezoneLabel.skyBacking,
    );
  }

  @override
  bool shouldRepaint(_BackingPainter oldDelegate) => false;
}
