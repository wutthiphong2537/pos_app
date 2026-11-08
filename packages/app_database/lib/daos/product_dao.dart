import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/categories.dart';
import '../tables/products.dart';

part 'product_dao.g.dart';

@DriftAccessor(tables: [Products, Categories])
class ProductDao extends DatabaseAccessor<AppDatabase> with _$ProductDaoMixin {
  ProductDao(super.db);

  Future<List<Product>> getAllActive() => (select(products)
        ..where((row) => row.isActive.equals(true))
        ..orderBy([(row) => OrderingTerm.asc(row.name)]))
      .get();

  Stream<List<Product>> watchAllActive() => (select(products)
        ..where((row) => row.isActive.equals(true))
        ..orderBy([(row) => OrderingTerm.asc(row.name)]))
      .watch();

  Future<Product?> findById(String id) =>
      (select(products)..where((row) => row.id.equals(id)))
          .getSingleOrNull();

  Future<Product?> findByBarcode(String barcode) => (select(products)
        ..where((row) => row.barcode.equals(barcode)))
      .getSingleOrNull();

  Future<Product?> findBySku(String sku) =>
      (select(products)..where((row) => row.sku.equals(sku)))
          .getSingleOrNull();

  Future<List<Product>> searchByName(String query) {
    final pattern = '%$query%';
    return (select(products)
          ..where(
            (row) =>
                row.isActive.equals(true) & row.name.like(pattern),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.name)]))
        .get();
  }

  Stream<List<Product>> watchAll() => (select(products)
        ..orderBy([(row) => OrderingTerm.asc(row.name)]))
      .watch();

  Future<List<Product>> getAll() => (select(products)
        ..orderBy([(row) => OrderingTerm.asc(row.name)]))
      .get();

  Future<int> setActive(String id, {required bool isActive}) =>
      (update(products)..where((row) => row.id.equals(id))).write(
        ProductsCompanion(
          isActive: Value(isActive),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );

  Future<int> insertProduct(ProductsCompanion product) =>
      into(products).insert(product);

  Future<bool> updateProduct(Product product) =>
      update(products).replace(product);

  Future<int> adjustStock(String productId, int delta) async {
    final product = await findById(productId);
    if (product == null) {
      return 0;
    }

    return (update(products)..where((row) => row.id.equals(productId))).write(
      ProductsCompanion(
        stock: Value(product.stock + delta),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<int> setPrimaryLocationId({
    required String productId,
    required String? locationId,
  }) =>
      (update(products)..where((row) => row.id.equals(productId))).write(
        ProductsCompanion(
          primaryLocationId: Value(locationId),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );
}
