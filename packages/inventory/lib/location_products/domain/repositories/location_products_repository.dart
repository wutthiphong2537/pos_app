import '../entities/location_assigned_product_entity.dart';

abstract interface class LocationProductsRepository {
  Future<List<LocationAssignedProductEntity>> listAssignedProducts(
    String locationId,
  );

  /// Resolves barcode, SKU, or unique name match. Returns null if not found.
  Future<String?> resolveProductId(String query);

  /// Returns true if newly added, false if already assigned.
  Future<bool> addProduct({
    required String locationId,
    required String productId,
  });

  Future<void> removeProduct({
    required String locationId,
    required String productId,
  });
}
