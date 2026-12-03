import 'dart:typed_data';

/// Encodes [text] as Windows-874 / CP874 bytes for ESC/POS Thai printers.
///
/// `esc_pos_utils_plus` still uses `latin1` for [Generator.text], which throws on
/// Thai. Callers must use [Generator.textEncoded] with these bytes and
/// `PosStyles(codeTable: 'CP874')`.
Uint8List encodeCp874(String text) {
  final out = BytesBuilder(copy: false);
  for (final codePoint in text.runes) {
    out.addByte(_cp874Byte(codePoint));
  }
  return out.toBytes();
}

int _cp874Byte(int codePoint) {
  if (codePoint <= 0x7F) {
    return codePoint;
  }
  if (codePoint == 0x00A0) {
    return 0xA0;
  }
  // Thai consonants / vowels / digits: U+0E01..U+0E3A → 0xA1..0xDA
  if (codePoint >= 0x0E01 && codePoint <= 0x0E3A) {
    return codePoint - 0x0E01 + 0xA1;
  }
  // ฿ and remaining Thai: U+0E3F..U+0E5B → 0xDF..0xFB
  if (codePoint >= 0x0E3F && codePoint <= 0x0E5B) {
    return codePoint - 0x0E3F + 0xDF;
  }
  return 0x3F; // '?'
}
