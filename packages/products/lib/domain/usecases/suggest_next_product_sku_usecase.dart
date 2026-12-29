import 'package:injectable/injectable.dart';

import '../repositories/product_repository.dart';
import '../utils/suggest_next_product_sku.dart';

@injectable
class SuggestNextProductSkuUseCase {
  const SuggestNextProductSkuUseCase(this._repository);

  final ProductRepository _repository;

  Future<String> call({DateTime? now}) async {
    final products = await _repository.getProductsForExport(
      includeInactive: true,
    );
    return suggestNextProductSku(products.map((p) => p.sku), now: now);
  }
}