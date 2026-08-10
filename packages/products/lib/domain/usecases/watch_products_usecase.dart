import 'package:injectable/injectable.dart';

import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

@injectable
class WatchProductsUseCase {
  const WatchProductsUseCase(this._repository);

  final ProductRepository _repository;

  Stream<List<ProductEntity>> call() => _repository.watchProducts();
}
