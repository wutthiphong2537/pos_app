import 'package:injectable/injectable.dart';

import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

@injectable
class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repository);

  final CategoryRepository _repository;

  Future<List<CategoryEntity>> call() => _repository.getCategories();
}
