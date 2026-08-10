import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/categories.dart';
import '../tables/products.dart';
import '../tables/sale_items.dart';
import '../tables/sales.dart';

part 'sync_entity_dao.g.dart';

@DriftAccessor(
  tables: [
    Sales,
    SaleItems,
    Products,
    Categories,
  ],
)
class SyncEntityDao extends DatabaseAccessor<AppDatabase>
    with _$SyncEntityDaoMixin {
  SyncEntityDao(super.db);

  Future<Sale?> findSale(String id) =>
      (select(sales)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<SaleItem>> findSaleItems(String saleId) =>
      (select(saleItems)..where((row) => row.saleId.equals(saleId))).get();

  Future<void> markSaleSynced(String saleId) async {
    await (update(sales)..where((row) => row.id.equals(saleId))).write(
      SalesCompanion(
        syncStatus: const Value('synced'),
        syncedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<Product?> findProduct(String id) =>
      (select(products)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<void> markProductSynced(String productId) async {
    await (update(products)..where((row) => row.id.equals(productId))).write(
      ProductsCompanion(
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> updateProductImageFields({
    required String productId,
    String? imageStoragePath,
    String? imageUrl,
    DateTime? imageUpdatedAt,
  }) async {
    await (update(products)..where((row) => row.id.equals(productId))).write(
      ProductsCompanion(
        imageStoragePath: Value(imageStoragePath),
        imageUrl: Value(imageUrl),
        imageUpdatedAt: Value(imageUpdatedAt),
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> clearProductImageFields(String productId) async {
    await (update(products)..where((row) => row.id.equals(productId))).write(
      ProductsCompanion(
        imageLocalPath: const Value(null),
        imageStoragePath: const Value(null),
        imageUrl: const Value(null),
        imageUpdatedAt: const Value(null),
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<Product>> getProductsEligibleForPull() => select(products).get();

  Future<List<Category>> getAllCategories() => select(categories).get();

  Future<void> upsertProductFromRemote(ProductsCompanion product) async {
    await into(products).insertOnConflictUpdate(product);
  }

  Future<void> upsertCategoryFromRemote(CategoriesCompanion category) async {
    await into(categories).insertOnConflictUpdate(category);
  }
}
