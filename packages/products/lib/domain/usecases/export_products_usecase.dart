import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/exported_excel_file.dart';
import '../repositories/product_excel_repository.dart';

@injectable
class ExportProductsUseCase
    extends BaseUseCase<ExportProductsParams, ExportedExcelFile> {
  ExportProductsUseCase(this._repository);

  final ProductExcelRepository _repository;

  @override
  Future<ExportedExcelFile> call(ExportProductsParams params) =>
      _repository.exportProducts(params);
}
