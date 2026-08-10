import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../repositories/category_repository.dart';

class DeleteCategoryParams {
  const DeleteCategoryParams({required this.id});

  final String id;
}

@injectable
class DeleteCategoryUseCase extends BaseUseCase<DeleteCategoryParams, void> {
  DeleteCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  @override
  Future<void> call(DeleteCategoryParams params) =>
      _repository.deleteCategory(params.id);
}
