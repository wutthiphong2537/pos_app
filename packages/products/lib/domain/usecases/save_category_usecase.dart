import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class SaveCategoryParams {
  const SaveCategoryParams({required this.category});

  final CategoryEntity category;
}

@injectable
class SaveCategoryUseCase extends BaseUseCase<SaveCategoryParams, void> {
  SaveCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  @override
  Future<void> call(SaveCategoryParams params) =>
      _repository.saveCategory(params.category);
}
