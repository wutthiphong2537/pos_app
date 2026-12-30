String pointLedgerReasonLabel(String? reason) {
  return switch (reason) {
    'sale_earn' => 'ได้แต้มจากบิล',
    'sale_redeem' => 'ใช้แต้มในบิล',
    'sale_void' => 'ยกเลิกบิล',
    'opening' => 'แต้มเริ่มต้น',
    'manual_adjust' => 'ปรับแต้ม',
    _ => 'ปรับแต้ม',
  };
}
