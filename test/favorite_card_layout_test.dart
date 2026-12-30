import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/features/favorites/widgets/favorite_clock_list_widget.dart';

void main() {
  test('短い都市名は時計の横に収まり、長い都市名は収まらない', () {
    // テスト用フォント（Ahem）は 1 字 = フォントサイズ幅（28px）
    expect(
      cityNameFitsBesideClock(name: '東京', maxWidth: 300, clockWidth: 170),
      isTrue,
    );
    expect(
      cityNameFitsBesideClock(name: 'ニューヨーク', maxWidth: 300, clockWidth: 170),
      isFalse,
    );
    // 幅が広ければ長い名前も横に並ぶ
    expect(
      cityNameFitsBesideClock(name: 'ニューヨーク', maxWidth: 600, clockWidth: 170),
      isTrue,
    );
  });
}
