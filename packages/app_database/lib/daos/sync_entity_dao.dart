import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/categories.dart';
import '../tables/product_batches.dart';
import '../tables/product_location_assignments.dart';
import '../tables/product_stock_by_location.dart';
import '../tables/products.dart';
import '../tables/sale_items.dart';
import '../tables/sales.dart';
import '../tables/storage_locations.dart';

part 'sync_entity_dao.g.dart';

@DriftAccessor(
  tables: [
    Sales,
    SaleItems,
    Products,
    ProductBatches,
    ProductStockByLocation,
    ProductLocationAssignments,
    Categories,
    StorageLocations,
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

  /// Keeps `updatedAt` as pushed so a later web edit (newer `updatedAt`) is
  /// still pulled.
  Future<void> markProductSynced(String productId) async {
    await (update(products)..where((row) => row.id.equals(productId))).write(
      const ProductsCompanion(syncStatus: Value('synced')),
    );
  }

  Future<void> updateProductImageFields({
    required String productId,
    String? imageStoragePath,
    String? imageUrl,
    DateTime? imageUpdatedAt,
    String? imageLocalPath,
  }) async {
    await (update(products)..where((row) => row.id.equals(productId))).write(
      ProductsCompanion(
        imageStoragePath: Value(imageStoragePath),
        imageUrl: Value(imageUrl),
        imageUpdatedAt: Value(imageUpdatedAt),
        imageLocalPath: imageLocalPath == null
            ? const Value.absent()
            : Value(imageLocalPath),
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

  Future<List<Product>> getProductsNeedingImageDownload() =>
      (select(products)..where(
            (row) =>
                row.imageUrl.isNotNull() &
                (row.imageLocalPath.isNull() | row.imageLocalPath.equals('')),
          ))
          .get();

  Future<List<Category>> getAllCategories() => select(categories).get();

  Future<void> upsertProductFromRemote(ProductsCompanion product) async {
    await into(products).insertOnConflictUpdate(product);
  }

  Future<void> upsertCategoryFromRemote(CategoriesCompanion category) async {
    await into(categories).insertOnConflictUpdate(category);
  }

  Future<ProductBatch?> findProductBatch(String id) =>
      (select(productBatches)..where((row) => row.id.equals(id)))
          .getSingleOrNull();

  Future<void> markProductBatchSynced(String batchId) async {
    await (update(productBatches)..where((row) => row.id.equals(batchId))).write(
      ProductBatchesCompanion(
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<ProductBatch>> getProductBatchesEligibleForPull() =>
      select(productBatches).get();

  Future<void> upsertProductBatchFromRemote(
    ProductBatchesCompanion batch,
  ) async {
    await into(productBatches).insertOnConflictUpdate(batch);
  }

  Future<StorageLocation?> findStorageLocation(String id) =>
      (select(storageLocations)..where((row) => row.id.equals(id)))
          .getSingleOrNull();

  Future<void> markStorageLocationSynced(String locationId) async {
    await (update(storageLocations)
          ..where((row) => row.id.equals(locationId)))
        .write(
      StorageLocationsCompanion(
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<StorageLocation>> getStorageLocationsEligibleForPull() =>
      select(storageLocations).get();

  Future<void> upsertStorageLocationFromRemote(
    StorageLocationsCompanion location,
  ) async {
    await into(storageLocations).insertOnConflictUpdate(location);
  }

  Future<ProductLocationStock?> findProductLocationStock(String id) =>
      (select(productStockByLocation)..where((row) => row.id.equals(id)))
          .getSingleOrNull();

  Future<void> markProductLocationStockSynced(String id) async {
    await (update(productStockByLocation)..where((row) => row.id.equals(id)))
        .write(
      ProductStockByLocationCompanion(
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<ProductLocationStock>> getProductLocationStockEligibleForPull() =>
      select(productStockByLocation).get();

  Future<void> upsertProductLocationStockFromRemote(
    ProductStockByLocationCompanion row,
  ) async {
    await into(productStockByLocation).insertOnConflictUpdate(row);
  }

  Future<ProductLocationAssignment?> findProductLocationAssignment(String id) =>
      (select(productLocationAssignments)..where((row) => row.id.equals(id)))
          .getSingleOrNull();

  Future<void> markProductLocationAssignmentSynced(String id) async {
    await (update(productLocationAssignments)..where((row) => row.id.equals(id)))
        .write(
      ProductLocationAssignmentsCompanion(
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<ProductLocationAssignment>>
      getProductLocationAssignmentsEligibleForPull() =>
          select(productLocationAssignments).get();

  Future<void> upsertProductLocationAssignmentFromRemote(
    ProductLocationAssignmentsCompanion row,
  ) async {
    await into(productLocationAssignments).insertOnConflictUpdate(row);
  }

  Future<void> deleteProductLocationAssignment(String id) =>
      (delete(productLocationAssignments)..where((row) => row.id.equals(id)))
          .go();
}
