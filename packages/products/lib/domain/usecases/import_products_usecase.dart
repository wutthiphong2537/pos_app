import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/product_import_mode.dart';
import '../entities/product_import_result.dart';
import '../repositories/product_excel_repository.dart';

class ImportProductsParams {
  const ImportProductsParams({
    required this.filePath,
    this.mode = ProductImportMode.upsert,
  });

  final String filePath;
  final ProductImportMode mode;
}

@injectable
class ImportProductsUseCase
    extends BaseUseCase<ImportProductsParams, ProductImportResult> {
  ImportProductsUseCase(this._repository);

  final ProductExcelRepository _repository;

  @override
  Future<ProductImportResult> call(ImportProductsParams params) =>
      _repository.importProducts(params.filePath, params.mode);
}
