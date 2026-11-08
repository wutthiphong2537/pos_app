import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../repositories/category_repository.dart';

class MoveCategoryParams {
  const MoveCategoryParams({
    required this.categoryId,
    required this.up,
  });

  final String categoryId;
  final bool up;
}

@injectable
class MoveCategoryUseCase extends BaseUseCase<MoveCategoryParams, void> {
  MoveCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  @override
  Future<void> call(MoveCategoryParams params) => _repository.moveCategory(
        params.categoryId,
        up: params.up,
      );
}
