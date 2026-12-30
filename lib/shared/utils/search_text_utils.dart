/// 検索用に文字をそろえる
///
/// ひらがなはカタカナに、全角の英数字・記号は半角に、英字は小文字にする。
/// 検索語と検索対象の両方に使うことで、「ぱり」でも「パリ」が見つかる。
String normalizeForSearch(String text) {
  final buffer = StringBuffer();
  for (final code in text.trim().codeUnits) {
    if (code >= 0x3041 && code <= 0x3096) {
      buffer.writeCharCode(code + 0x60); // ひらがな → カタカナ
    } else if (code >= 0xFF01 && code <= 0xFF5E) {
      buffer.writeCharCode(code - 0xFEE0); // 全角英数字・記号 → 半角
    } else if (code == 0x3000) {
      buffer.write(' ');
    } else {
      buffer.writeCharCode(code);
    }
  }
  return buffer.toString().toLowerCase();
}
