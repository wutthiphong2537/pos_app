import '../entities/exported_excel_file.dart';
import '../entities/product_import_mode.dart';
import '../entities/product_import_preview.dart';
import '../entities/product_import_result.dart';

class ExportProductsParams {
  const ExportProductsParams({
    this.categoryId,
    this.includeInactive = true,
  });

  final String? categoryId;
  final bool includeInactive;
}

abstract interface class ProductExcelRepository {
  Future<ExportedExcelFile> exportProducts(ExportProductsParams params);

  Future<ExportedExcelFile> exportTemplate();

  Future<ProductImportPreview> previewImport(
    String filePath,
    ProductImportMode mode,
  );

  Future<ProductImportResult> importProducts(
    String filePath,
    ProductImportMode mode,
  );
}
