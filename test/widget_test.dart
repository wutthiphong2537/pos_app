import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/flavors.dart';

void main() {
  test('F.title defaults to POS when flavor is unset', () {
    expect(F.title, 'POS');
  });
}
