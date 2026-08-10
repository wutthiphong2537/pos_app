import '../entities/category_entity.dart';
import '../entities/product_entity.dart';

abstract interface class ProductRepository {
  Stream<List<ProductEntity>> watchProducts();

  Stream<List<ProductEntity>> watchActiveProducts();

  Future<ProductEntity?> getProductById(String id);

  Future<ProductEntity?> findByBarcode(String barcode);

  Future<ProductEntity?> findBySku(String sku);

  Future<List<CategoryEntity>> getCategories();

  Future<String?> resolveCategoryId(String? categoryName);

  Future<void> saveProduct(
    ProductEntity product, {
    String? pendingImagePath,
    bool removeImage = false,
  });

  Future<void> deactivateProduct(String id);

  Future<List<ProductEntity>> getProductsForExport({
    String? categoryId,
    bool includeInactive = true,
  });
}
