import 'package:injectable/injectable.dart';

import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

@injectable
class GetProductUseCase {
  const GetProductUseCase(this._repository);

  final ProductRepository _repository;

  Future<ProductEntity?> call(String id) => _repository.getProductById(id);
}
