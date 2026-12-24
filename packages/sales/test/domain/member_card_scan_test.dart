import 'package:sales/domain/loyalty/member_card_scan.dart';
import 'package:test/test.dart';

void main() {
  test('parses POSCU payload to member code', () {
    expect(parseMemberCardCode('POSCU:CU000123'), 'CU000123');
    expect(parseMemberCardCode('  POSCU:CU000001  '), 'CU000001');
  });

  test('returns null when not a member card scan', () {
    expect(parseMemberCardCode('CU000123'), isNull);
    expect(parseMemberCardCode('8850999123456'), isNull);
    expect(parseMemberCardCode('POSLOC:abc'), isNull);
    expect(parseMemberCardCode('poscu:CU000123'), isNull);
  });

  test('returns null when prefix has empty code', () {
    expect(parseMemberCardCode('POSCU:'), isNull);
    expect(parseMemberCardCode('POSCU:   '), isNull);
  });
}
