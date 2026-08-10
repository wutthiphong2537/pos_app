import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class SaveProductParams {
  const SaveProductParams({
    required this.product,
    this.pendingImagePath,
    this.removeImage = false,
  });

  final ProductEntity product;
  final String? pendingImagePath;
  final bool removeImage;
}

@injectable
class SaveProductUseCase extends BaseUseCase<SaveProductParams, void> {
  SaveProductUseCase(this._repository);

  final ProductRepository _repository;

  @override
  Future<void> call(SaveProductParams params) => _repository.saveProduct(
        params.product,
        pendingImagePath: params.pendingImagePath,
        removeImage: params.removeImage,
      );
}
