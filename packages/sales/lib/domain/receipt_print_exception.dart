class ReceiptPrintException implements Exception {
  const ReceiptPrintException(this.message);

  final String message;

  @override
  String toString() => message;
}
