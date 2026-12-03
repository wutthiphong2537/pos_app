enum PrintDocumentKind {
  receipt,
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
        PrintDocumentKind.receipt => 'ใบเสร็จ',
        PrintDocumentKind.priceTag => 'ป้ายราคา',
        PrintDocumentKind.shelfTag => 'ป้ายชั้นวาง',
      };
}
