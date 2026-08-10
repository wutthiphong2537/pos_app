import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/exported_excel_file.dart';
import '../repositories/product_excel_repository.dart';

@injectable
class ExportProductTemplateUseCase extends BaseUseCase<NoParams, ExportedExcelFile> {
  ExportProductTemplateUseCase(this._repository);

  final ProductExcelRepository _repository;

  @override
  Future<ExportedExcelFile> call(NoParams params) => _repository.exportTemplate();
}
