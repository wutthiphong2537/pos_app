import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/exported_excel_file.dart';
import '../entities/product_import_result.dart';
import '../repositories/product_excel_repository.dart';

class ExportImportErrorsParams {
  const ExportImportErrorsParams({
    required this.sourceFilePath,
    required this.errors,
  });

  final String sourceFilePath;
  final List<ProductImportRowError> errors;
}

@injectable
class ExportImportErrorsUseCase
    extends BaseUseCase<ExportImportErrorsParams, ExportedExcelFile> {
  ExportImportErrorsUseCase(this._repository);

  final ProductExcelRepository _repository;

  @override
  Future<ExportedExcelFile> call(ExportImportErrorsParams params) =>
      _repository.exportImportErrors(
        sourceFilePath: params.sourceFilePath,
        errors: params.errors,
      );
}
