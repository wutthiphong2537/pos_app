import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../models/assigned_product_at_location.dart';
import '../tables/product_location_assignments.dart';
import '../tables/products.dart';
import '../tables/storage_locations.dart';

part 'product_location_assignment_dao.g.dart';

class ReplaceProductLocationAssignmentsResult {
  const ReplaceProductLocationAssignmentsResult({
    required this.upsertedIds,
    required this.deletedIds,
  });

  final List<String> upsertedIds;
  final List<String> deletedIds;
}

@DriftAccessor(tables: [ProductLocationAssignments, Products, StorageLocations])
class ProductLocationAssignmentDao extends DatabaseAccessor<AppDatabase>
    with _$ProductLocationAssignmentDaoMixin {
  ProductLocationAssignmentDao(super.db);

  static const _uuid = Uuid();

  Future<List<ProductLocationAssignment>> listForProduct(String productId) =>
      (select(productLocationAssignments)
            ..where((row) => row.productId.equals(productId))
            ..orderBy([(row) => OrderingTerm.asc(row.updatedAt)]))
          .get();

  Future<List<String>> locationIdsForProduct(String productId) async {
    final rows = await listForProduct(productId);
    return rows.map((row) => row.locationId).toList();
  }

  Future<List<AssignedProductAtLocation>> listAssignedProducts(
    String locationId,
  ) async {
    final rows =
        await (select(productLocationAssignments).join([
                innerJoin(
                  products,
                  products.id.equalsExp(productLocationAssignments.productId),
                ),
              ])
              ..where(
                productLocationAssignments.locationId.equals(locationId) &
                    products.isActive.equals(true),
              )
              ..orderBy([OrderingTerm.asc(products.name)]))
            .get();

    return rows.map((row) {
      final product = row.readTable(products);
      return AssignedProductAtLocation(
        productId: product.id,
        name: product.name,
        barcode: product.barcode,
        sku: product.sku,
        isPrimary: product.primaryLocationId == locationId,
      );
    }).toList();
  }

  Future<ProductLocationAssignment?> findAssignment({
    required String productId,
    required String locationId,
  }) =>
      (select(productLocationAssignments)..where(
            (row) =>
                row.productId.equals(productId) &
                row.locationId.equals(locationId),
          ))
          .getSingleOrNull();

  /// Returns assignment id. If already exists, returns existing id without insert.
  Future<String> addAssignment({
    required String productId,
    required String locationId,
  }) async {
    final existing = await findAssignment(
      productId: productId,
      locationId: locationId,
    );
    if (existing != null) {
      return existing.id;
    }

    final id = _uuid.v4();
    final now = DateTime.now();
    await into(productLocationAssignments).insert(
      ProductLocationAssignmentsCompanion.insert(
        id: id,
        productId: productId,
        locationId: locationId,
        updatedAt: now,
        syncStatus: const Value('pending'),
      ),
    );
    return id;
  }

  /// Returns deleted assignment id, or null if none existed.
  Future<String?> removeAssignment({
    required String productId,
    required String locationId,
  }) async {
    final existing = await findAssignment(
      productId: productId,
      locationId: locationId,
    );
    if (existing == null) {
      return null;
    }

    await (delete(
      productLocationAssignments,
    )..where((row) => row.id.equals(existing.id))).go();
    return existing.id;
  }

  Future<List<ProductLocationAssignment>> getAllForPull() =>
      select(productLocationAssignments).get();

  Future<ProductLocationAssignment?> findById(String id) => (select(
    productLocationAssignments,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<ReplaceProductLocationAssignmentsResult> replaceForProduct({
    required String productId,
    required List<String> locationIds,
  }) async {
    final now = DateTime.now();
    final existing = await listForProduct(productId);
    final existingByLocation = {
      for (final row in existing) row.locationId: row,
    };

    final uniqueLocationIds = <String>{};
    for (final id in locationIds) {
      final trimmed = id.trim();
      if (trimmed.isNotEmpty) {
        uniqueLocationIds.add(trimmed);
      }
    }

    final upsertedIds = <String>[];
    final deletedIds = <String>[];

    for (final locationId in uniqueLocationIds) {
      final existingRow = existingByLocation.remove(locationId);
      if (existingRow != null) {
        await (update(
          productLocationAssignments,
        )..where((row) => row.id.equals(existingRow.id))).write(
          ProductLocationAssignmentsCompanion(
            updatedAt: Value(now),
            syncStatus: const Value('pending'),
          ),
        );
        upsertedIds.add(existingRow.id);
      } else {
        final id = _uuid.v4();
        await into(productLocationAssignments).insert(
          ProductLocationAssignmentsCompanion.insert(
            id: id,
            productId: productId,
            locationId: locationId,
            updatedAt: now,
            syncStatus: const Value('pending'),
          ),
        );
        upsertedIds.add(id);
      }
    }

    for (final removed in existingByLocation.values) {
      await (delete(
        productLocationAssignments,
      )..where((row) => row.id.equals(removed.id))).go();
      deletedIds.add(removed.id);
    }

    return ReplaceProductLocationAssignmentsResult(
      upsertedIds: upsertedIds,
      deletedIds: deletedIds,
    );
  }

  Future<void> upsertFromRemote(ProductLocationAssignmentsCompanion row) =>
      into(productLocationAssignments).insertOnConflictUpdate(row);

  Future<void> deleteById(String id) => (delete(
    productLocationAssignments,
  )..where((row) => row.id.equals(id))).go();

  Future<void> markSynced(String id) async {
    await (update(
      productLocationAssignments,
    )..where((row) => row.id.equals(id))).write(
      ProductLocationAssignmentsCompanion(
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
