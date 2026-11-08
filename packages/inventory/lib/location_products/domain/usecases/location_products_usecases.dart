import 'package:injectable/injectable.dart';

import '../../../domain/entities/storage_location_entity.dart';
import '../../../domain/repositories/storage_location_repository.dart';
import '../entities/location_assigned_product_entity.dart';
import '../repositories/location_products_repository.dart';

@injectable
class GetLocationAssignedProductsUseCase {
  GetLocationAssignedProductsUseCase(this._repository);

  final LocationProductsRepository _repository;

  Future<List<LocationAssignedProductEntity>> call(String locationId) =>
      _repository.listAssignedProducts(locationId);
}

@injectable
class GetStorageLocationByIdUseCase {
  GetStorageLocationByIdUseCase(this._repository);

  final StorageLocationRepository _repository;

  Future<StorageLocationEntity?> call(String id) =>
      _repository.getLocationById(id);
}

class ResolveProductForLocationParams {
  const ResolveProductForLocationParams({required this.query});

  final String query;
}

@injectable
class ResolveProductForLocationUseCase {
  ResolveProductForLocationUseCase(this._repository);

  final LocationProductsRepository _repository;

  Future<String?> call(ResolveProductForLocationParams params) =>
      _repository.resolveProductId(params.query);
}

class AddProductToLocationParams {
  const AddProductToLocationParams({
    required this.locationId,
    required this.productId,
  });

  final String locationId;
  final String productId;
}

@injectable
class AddProductToLocationUseCase {
  AddProductToLocationUseCase(this._repository);

  final LocationProductsRepository _repository;

  /// Returns true if newly added.
  Future<bool> call(AddProductToLocationParams params) =>
      _repository.addProduct(
        locationId: params.locationId,
        productId: params.productId,
      );
}

class RemoveProductFromLocationParams {
  const RemoveProductFromLocationParams({
    required this.locationId,
    required this.productId,
  });

  final String locationId;
  final String productId;
}

@injectable
class RemoveProductFromLocationUseCase {
  RemoveProductFromLocationUseCase(this._repository);

  final LocationProductsRepository _repository;

  Future<void> call(RemoveProductFromLocationParams params) =>
      _repository.removeProduct(
        locationId: params.locationId,
        productId: params.productId,
      );
}
