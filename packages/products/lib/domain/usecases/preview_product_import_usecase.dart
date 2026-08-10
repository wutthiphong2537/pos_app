import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/product_import_mode.dart';
import '../entities/product_import_preview.dart';
import '../repositories/product_excel_repository.dart';

class PreviewProductImportParams {
  const PreviewProductImportParams({
    required this.filePath,
    this.mode = ProductImportMode.upsert,
  });

  final String filePath;
  final ProductImportMode mode;
}

@injectable
class PreviewProductImportUseCase
    extends BaseUseCase<PreviewProductImportParams, ProductImportPreview> {
  PreviewProductImportUseCase(this._repository);

  final ProductExcelRepository _repository;

  @override
  Future<ProductImportPreview> call(PreviewProductImportParams params) =>
      _repository.previewImport(params.filePath, params.mode);
}
