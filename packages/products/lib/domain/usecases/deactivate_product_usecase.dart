import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../repositories/product_repository.dart';

class DeactivateProductParams {
  const DeactivateProductParams({required this.id});

  final String id;
}

@injectable
class DeactivateProductUseCase extends BaseUseCase<DeactivateProductParams, void> {
  DeactivateProductUseCase(this._repository);

  final ProductRepository _repository;

  @override
  Future<void> call(DeactivateProductParams params) =>
      _repository.deactivateProduct(params.id);
}
