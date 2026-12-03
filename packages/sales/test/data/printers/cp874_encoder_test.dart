import 'package:flutter_test/flutter_test.dart';
import 'package:sales/data/printers/cp874_encoder.dart';

void main() {
  test('encodes ASCII unchanged', () {
    expect(encodeCp874('TEST-REC'), [84, 69, 83, 84, 45, 82, 69, 67]);
  });

  test('encodes Thai receipt label without throwing', () {
    final bytes = encodeCp874('เลขที่: TEST-REC');
    expect(bytes, isNotEmpty);
    expect(bytes, containsAll([0x3A, 0x20, 84])); // ": T"
    // เ (U+0E40) → 0xE0
    expect(bytes.first, 0xE0);
  });

  test('maps baht sign', () {
    expect(encodeCp874('฿'), [0xDF]);
  });
}
