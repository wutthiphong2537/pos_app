import 'package:flutter_test/flutter_test.dart';
import 'package:sales/domain/promptpay/prompt_pay_qr_payload.dart';

void main() {
  test('builds PromptPay payload for a Thai mobile number', () {
    final payload = PromptPayQrPayload.build(
      target: '0812345678',
      amount: 100,
    );

    expect(payload.startsWith('000201'), isTrue);
    expect(payload.contains('A000000677010111'), isTrue);
    expect(payload.contains('0066812345678'), isTrue);
    expect(payload.contains('5406100.00'), isTrue);
    expect(payload.substring(payload.length - 4), matches(RegExp(r'^[0-9A-F]{4}$')));
  });

  test('builds PromptPay payload for a 13-digit national ID', () {
    final payload = PromptPayQrPayload.build(
      target: '1234567890123',
      amount: 50.5,
    );

    expect(payload.contains('1234567890123'), isTrue);
    expect(payload.contains('540550.50'), isTrue);
  });
}
