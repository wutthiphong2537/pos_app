import 'package:injectable/injectable.dart';

import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

@injectable
class WatchCategoriesUseCase {
  const WatchCategoriesUseCase(this._repository);

  final CategoryRepository _repository;

  Stream<List<CategoryEntity>> call() => _repository.watchCategories();
}
