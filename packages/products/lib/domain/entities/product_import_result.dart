class ProductImportRowError {
  const ProductImportRowError({
    required this.rowNumber,
    required this.message,
  });

  final int rowNumber;
  final String message;
}

class ProductImportResult {
  const ProductImportResult({
    required this.created,
    required this.updated,
    required this.skipped,
    required this.failed,
    required this.errors,
  });

  final int created;
  final int updated;
  final int skipped;
  final int failed;
  final List<ProductImportRowError> errors;
}
