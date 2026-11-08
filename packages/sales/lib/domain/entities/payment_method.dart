enum PaymentMethod {
  cash,
  transfer,
  promptPay,
  card;

  String get label => switch (this) {
        PaymentMethod.cash => 'เงินสด',
        PaymentMethod.transfer => 'โอน',
        PaymentMethod.promptPay => 'QR PromptPay',
        PaymentMethod.card => 'บัตร',
      };

  bool get recordsChange => this == PaymentMethod.cash;

  static PaymentMethod fromStorage(String? value) {
    return PaymentMethod.values.firstWhere(
      (method) => method.name == value,
      orElse: () => PaymentMethod.cash,
    );
  }
}
