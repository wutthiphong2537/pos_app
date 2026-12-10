enum PrintDocumentKind {
  receipt,
  moneyServiceSlip,
  transferSlip,
  priceTag,
  shelfTag;

  String get storageKey => name;

  static PrintDocumentKind? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    for (final value in PrintDocumentKind.values) {
      if (value.name == raw) {
        return value;
      }
    }
    return null;
  }

  String get labelTh => switch (this) {
        PrintDocumentKind.receipt => 'ใบเสร็จบิลขาย',
        PrintDocumentKind.moneyServiceSlip => 'ใบเสร็จเติมเงิน',
        PrintDocumentKind.transferSlip => 'ใบเสร็จการโอนเงิน',
        PrintDocumentKind.priceTag => 'ป้ายราคา',
        PrintDocumentKind.shelfTag => 'ป้ายชั้นวาง',
      };

  bool get usesReceiptLayout =>
      this == PrintDocumentKind.receipt ||
      this == PrintDocumentKind.moneyServiceSlip ||
      this == PrintDocumentKind.transferSlip;
}
