import 'product_import_mode.dart';
import 'product_import_row.dart';

enum ProductImportPreviewAction { create, update, skip }

class ProductImportRowPreview {
  const ProductImportRowPreview({
    required this.row,
    this.error,
    this.plannedAction,
  });

  final ProductImportRow row;
  final String? error;
  final ProductImportPreviewAction? plannedAction;

  bool get hasError => error != null;
}

class ProductImportPreview {
  const ProductImportPreview({
    required this.rows,
    required this.mode,
  });

  final List<ProductImportRowPreview> rows;
  final ProductImportMode mode;

  int get validCount => rows.where((row) => !row.hasError).length;

  int get errorCount => rows.where((row) => row.hasError).length;

  bool get canImport => validCount > 0;
}
