import 'package:injectable/injectable.dart';

import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

@injectable
class FindProductForSaleUseCase {
  const FindProductForSaleUseCase(this._repository);

  final ProductRepository _repository;

  Future<ProductEntity?> call(String identifier) async {
    final trimmed = identifier.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final byBarcode = await _repository.findByBarcode(trimmed);
    if (byBarcode != null) {
      return byBarcode;
    }

    return _repository.findBySku(trimmed);
  }
}
