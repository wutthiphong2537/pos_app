import 'package:sales/domain/coupons/coupon_code.dart';
import 'package:test/test.dart';

void main() {
  test('parses POSCP payload to coupon code', () {
    expect(parseCouponScan('POSCP:Z647UGJ4'), 'Z647UGJ4');
    expect(parseCouponScan('  poscp:z647ugj4  '), 'Z647UGJ4');
  });

  test('parses truncated Code 128 prefix from slips missing PO', () {
    expect(parseCouponScan('SCP:Z647UGJ4'), 'Z647UGJ4');
    expect(parseCouponScan('{BSCP:Z647UGJ4'), 'Z647UGJ4');
    expect(parseCouponScan('{BPOSCP:Z647UGJ4'), 'Z647UGJ4');
  });

  test('returns null when scan is not a coupon payload', () {
    expect(parseCouponScan('Z647UGJ4'), isNull);
    expect(parseCouponScan('8850999123456'), isNull);
    expect(parseCouponScan('POSCU:CU000123'), isNull);
    expect(parseCouponScan('SCP:'), isNull);
  });
}
