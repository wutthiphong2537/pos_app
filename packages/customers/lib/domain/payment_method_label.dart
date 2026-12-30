String paymentMethodLabel(String? value) {
  return switch (value) {
    'transfer' => 'โอน',
    'promptPay' => 'QR PromptPay',
    'card' => 'บัตร',
    _ => 'เงินสด',
  };
}
