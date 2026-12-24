import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../tables/product_batches.dart';
import '../tables/products.dart';
import '../tables/stock_movements.dart';
import '../tables/storage_locations.dart';
import 'storage_location_dao.dart';

part 'product_batch_dao.g.dart';

class BatchDeduction {
  const BatchDeduction({required this.batchId, required this.quantity});

  final String batchId;
  final int quantity;
}

@DriftAccessor(
  tables: [ProductBatches, Products, StockMovements, StorageLocations],
)
class ProductBatchDao extends DatabaseAccessor<AppDatabase>
    with _$ProductBatchDaoMixin {
  ProductBatchDao(super.db);

  static const _uuid = Uuid();

  DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  Future<int> countForProduct(String productId) async {
    final countExp = productBatches.id.count();
    final query = selectOnly(productBatches)
      ..addColumns([countExp])
      ..where(productBatches.productId.equals(productId));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<int> sumQuantity(String productId) async {
    final sumExp = productBatches.quantity.sum();
    final query = selectOnly(productBatches)
      ..addColumns([sumExp])
      ..where(productBatches.productId.equals(productId));
    final row = await query.getSingle();
    return row.read(sumExp) ?? 0;
  }

  Future<int> sumNonExpiredQuantity(String productId) async {
    final today = dateOnly(DateTime.now());
    final sumExp = productBatches.quantity.sum();
    final query = selectOnly(productBatches)
      ..addColumns([sumExp])
      ..where(
        productBatches.productId.equals(productId) &
            productBatches.quantity.isBiggerThanValue(0) &
            productBatches.expiryDate.isBiggerOrEqualValue(today),
      );
    final row = await query.getSingle();
    return row.read(sumExp) ?? 0;
  }

  Future<int> sumQuantityAtLocation({
    required String productId,
    required String locationId,
  }) async {
    final sumExp = productBatches.quantity.sum();
    final query = selectOnly(productBatches)
      ..addColumns([sumExp])
      ..where(
        productBatches.productId.equals(productId) &
            productBatches.locationId.equals(locationId),
      );
    final row = await query.getSingle();
    return row.read(sumExp) ?? 0;
  }

  Future<DateTime?> nearestExpiryDate(String productId) async {
    final today = dateOnly(DateTime.now());
    final row =
        await (select(productBatches)
              ..where(
                (batch) =>
                    batch.productId.equals(productId) &
                    batch.quantity.isBiggerThanValue(0) &
                    batch.expiryDate.isBiggerOrEqualValue(today),
              )
              ..orderBy([(batch) => OrderingTerm.asc(batch.expiryDate)])
              ..limit(1))
            .getSingleOrNull();
    return row?.expiryDate;
  }

  Future<bool> hasExpiredStock(String productId) async {
    final today = dateOnly(DateTime.now());
    final row =
        await (select(productBatches)
              ..where(
                (batch) =>
                    batch.productId.equals(productId) &
                    batch.quantity.isBiggerThanValue(0) &
                    batch.expiryDate.isSmallerThanValue(today),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  Future<bool> hasNearExpiryStock(String productId, int alertDays) async {
    final today = dateOnly(DateTime.now());
    final threshold = today.add(Duration(days: alertDays));
    final row =
        await (select(productBatches)
              ..where(
                (batch) =>
                    batch.productId.equals(productId) &
                    batch.quantity.isBiggerThanValue(0) &
                    batch.expiryDate.isBiggerOrEqualValue(today) &
                    batch.expiryDate.isSmallerOrEqualValue(threshold),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  Future<ProductBatch?> findById(String id) => (select(
    productBatches,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<ProductBatch>> getAllForPull() => select(productBatches).get();

  Future<List<StockMovement>> getMovementsForReference({
    required String referenceType,
    required String referenceId,
  }) =>
      (select(stockMovements)..where(
            (row) =>
                row.referenceType.equals(referenceType) &
                row.referenceId.equals(referenceId),
          ))
          .get();

  Future<String> addBatch({
    required String productId,
    required int quantity,
    required DateTime expiryDate,
    required String locationId,
    DateTime? receivedAt,
    String? lotCode,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'must be positive');
    }

    final now = DateTime.now();
    final batchId = _uuid.v4();
    await into(productBatches).insert(
      ProductBatchesCompanion.insert(
        id: batchId,
        productId: productId,
        quantity: Value(quantity),
        expiryDate: dateOnly(expiryDate),
        receivedAt: receivedAt ?? now,
        lotCode: Value(lotCode),
        locationId: Value(locationId),
        createdAt: now,
        updatedAt: now,
        syncStatus: const Value('pending'),
      ),
    );
    await syncProductStockFromBatches(productId);
    return batchId;
  }

  Future<void> upsertFromRemote(ProductBatchesCompanion batch) async {
    await into(productBatches).insertOnConflictUpdate(batch);
    await syncProductStockFromBatches(batch.productId.value);
  }

  Future<void> markSynced(String batchId) async {
    await (update(
      productBatches,
    )..where((row) => row.id.equals(batchId))).write(
      ProductBatchesCompanion(
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> syncProductStockFromBatches(String productId) async {
    final product = await (select(
      products,
    )..where((row) => row.id.equals(productId))).getSingleOrNull();
    if (product == null || !product.tracksExpiry) {
      return;
    }

    final total = await sumNonExpiredQuantity(productId);
    await (update(products)..where((row) => row.id.equals(productId))).write(
      ProductsCompanion(
        stock: Value(total),
        syncStatus: const Value('pending'),
      ),
    );
  }

  /// Ensures non-expired batch qty matches [targetStock] before sale / form save.
  Future<void> reconcileProductStock({
    required String productId,
    required int targetStock,
    String? preferredLocationId,
    int defaultShelfLifeDays = 7,
  }) async {
    if (targetStock < 0) {
      throw ArgumentError.value(targetStock, 'targetStock', 'must be >= 0');
    }

    final product = await (select(
      products,
    )..where((row) => row.id.equals(productId))).getSingleOrNull();
    if (product == null || !product.tracksExpiry) {
      return;
    }

    final sellable = await sumNonExpiredQuantity(productId);
    final delta = targetStock - sellable;
    if (delta == 0) {
      return;
    }

    if (delta > 0) {
      final locationId = await _resolveLocationId(
        preferredLocationId ?? product.primaryLocationId,
      );
      final shelfDays = product.defaultShelfLifeDays ?? defaultShelfLifeDays;
      await addBatch(
        productId: productId,
        quantity: delta,
        expiryDate: DateTime.now().add(Duration(days: shelfDays)),
        locationId: locationId,
      );
      return;
    }

    var remaining = -delta;
    final today = dateOnly(DateTime.now());
    final batches =
        await (select(productBatches)
              ..where(
                (batch) =>
                    batch.productId.equals(productId) &
                    batch.quantity.isBiggerThanValue(0) &
                    batch.expiryDate.isBiggerOrEqualValue(today),
              )
              ..orderBy([(batch) => OrderingTerm.asc(batch.expiryDate)]))
            .get();

    for (final batch in batches) {
      if (remaining <= 0) {
        break;
      }

      final remove = min(remaining, batch.quantity);
      await (update(
        productBatches,
      )..where((row) => row.id.equals(batch.id))).write(
        ProductBatchesCompanion(
          quantity: Value(batch.quantity - remove),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );
      remaining -= remove;
    }

    if (remaining > 0) {
      throw StateError('สต็อกไม่พอ (ไม่รวมล็อตที่หมดอายุแล้ว)');
    }

    await syncProductStockFromBatches(productId);
  }

  Future<String?> _tryResolveLocationId(String? preferred) async {
    try {
      return await _resolveLocationId(preferred);
    } on StateError {
      return null;
    }
  }

  Future<String> _resolveLocationId(String? preferred) async {
    if (preferred != null && preferred.isNotEmpty) {
      final match = await (select(
        storageLocations,
      )..where((row) => row.id.equals(preferred))).getSingleOrNull();
      if (match != null) {
        return match.id;
      }
    }

    final main =
        await (select(storageLocations)..where(
              (row) => row.code.upper().equals(
                StorageLocationDao.defaultLocationCode,
              ),
            ))
            .getSingleOrNull();
    if (main != null) {
      return main.id;
    }

    final firstActive =
        await (select(storageLocations)
              ..where((row) => row.isActive.equals(true))
              ..orderBy([
                (row) => OrderingTerm.asc(row.sortOrder),
                (row) => OrderingTerm.asc(row.code),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (firstActive != null) {
      return firstActive.id;
    }

    throw StateError('ยังไม่มีตำแหน่งจัดเก็บ — กรุณาตั้งค่าก่อน');
  }

  Future<List<StockMovementsCompanion>> deductFifoMovements({
    required String productId,
    required int quantity,
    required String referenceType,
    required String referenceId,
    required DateTime createdAt,
    String? note,
    bool allowNegative = false,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'must be positive');
    }

    final today = dateOnly(DateTime.now());
    final batches =
        await (select(productBatches)
              ..where(
                (batch) =>
                    batch.productId.equals(productId) &
                    batch.quantity.isBiggerThanValue(0),
              )
              ..orderBy([(batch) => OrderingTerm.asc(batch.expiryDate)]))
            .get();

    var remaining = quantity;
    final movements = <StockMovementsCompanion>[];

    for (final batch in batches) {
      if (remaining <= 0) {
        break;
      }
      if (dateOnly(batch.expiryDate).isBefore(today)) {
        continue;
      }

      final deduct = min(remaining, batch.quantity);
      await (update(
        productBatches,
      )..where((row) => row.id.equals(batch.id))).write(
        ProductBatchesCompanion(
          quantity: Value(batch.quantity - deduct),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );

      movements.add(
        StockMovementsCompanion.insert(
          id: _uuid.v4(),
          productId: productId,
          quantityDelta: -deduct,
          referenceType: referenceType,
          referenceId: referenceId,
          batchId: Value(batch.id),
          note: Value(note),
          createdAt: createdAt,
        ),
      );
      remaining -= deduct;
    }

    if (remaining > 0) {
      if (!allowNegative) {
        throw StateError('สต็อกไม่พอ (ไม่รวมล็อตที่หมดอายุแล้ว)');
      }
      movements.addAll(
        await _deductFifoRemainderAllowNegative(
          productId: productId,
          remaining: remaining,
          referenceType: referenceType,
          referenceId: referenceId,
          createdAt: createdAt,
          note: note,
        ),
      );
    }

    await syncProductStockFromBatches(productId);
    return movements;
  }

  Future<List<StockMovementsCompanion>> _deductFifoRemainderAllowNegative({
    required String productId,
    required int remaining,
    required String referenceType,
    required String referenceId,
    required DateTime createdAt,
    String? note,
  }) async {
    final product = await (select(
      products,
    )..where((row) => row.id.equals(productId))).getSingleOrNull();
    final locationId = await _tryResolveLocationId(product?.primaryLocationId);
    final today = dateOnly(DateTime.now());
    final shelfDays = product?.defaultShelfLifeDays ?? 7;

    final sellableBatch =
        await (select(productBatches)
              ..where(
                (batch) =>
                    batch.productId.equals(productId) &
                    batch.expiryDate.isBiggerOrEqualValue(today),
              )
              ..orderBy([(batch) => OrderingTerm.asc(batch.expiryDate)])
              ..limit(1))
            .getSingleOrNull();

    if (sellableBatch != null) {
      await (update(
        productBatches,
      )..where((row) => row.id.equals(sellableBatch.id))).write(
        ProductBatchesCompanion(
          quantity: Value(sellableBatch.quantity - remaining),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );
      return [
        StockMovementsCompanion.insert(
          id: _uuid.v4(),
          productId: productId,
          quantityDelta: -remaining,
          referenceType: referenceType,
          referenceId: referenceId,
          batchId: Value(sellableBatch.id),
          locationId: Value(sellableBatch.locationId ?? locationId),
          note: Value(note),
          createdAt: createdAt,
        ),
      ];
    }

    final batchId = _uuid.v4();
    final now = DateTime.now();
    await into(productBatches).insert(
      ProductBatchesCompanion.insert(
        id: batchId,
        productId: productId,
        quantity: Value(-remaining),
        expiryDate: today.add(Duration(days: shelfDays)),
        receivedAt: now,
        locationId: Value(locationId),
        createdAt: now,
        updatedAt: now,
        syncStatus: const Value('pending'),
      ),
    );
    return [
      StockMovementsCompanion.insert(
        id: _uuid.v4(),
        productId: productId,
        quantityDelta: -remaining,
        referenceType: referenceType,
        referenceId: referenceId,
        batchId: Value(batchId),
        locationId: Value(locationId),
        note: Value(note),
        createdAt: createdAt,
      ),
    ];
  }

  Future<List<StockMovementsCompanion>> deductFifoAtLocation({
    required String productId,
    required String locationId,
    required int quantity,
    required String referenceType,
    required String referenceId,
    required DateTime createdAt,
    String? note,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'must be positive');
    }

    final today = dateOnly(DateTime.now());
    final batches =
        await (select(productBatches)
              ..where(
                (batch) =>
                    batch.productId.equals(productId) &
                    batch.locationId.equals(locationId) &
                    batch.quantity.isBiggerThanValue(0),
              )
              ..orderBy([(batch) => OrderingTerm.asc(batch.expiryDate)]))
            .get();

    var remaining = quantity;
    final movements = <StockMovementsCompanion>[];

    for (final batch in batches) {
      if (remaining <= 0) {
        break;
      }
      if (dateOnly(batch.expiryDate).isBefore(today)) {
        continue;
      }

      final deduct = min(remaining, batch.quantity);
      await (update(
        productBatches,
      )..where((row) => row.id.equals(batch.id))).write(
        ProductBatchesCompanion(
          quantity: Value(batch.quantity - deduct),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );

      movements.add(
        StockMovementsCompanion.insert(
          id: _uuid.v4(),
          productId: productId,
          quantityDelta: -deduct,
          referenceType: referenceType,
          referenceId: referenceId,
          batchId: Value(batch.id),
          locationId: Value(locationId),
          note: Value(note),
          createdAt: createdAt,
        ),
      );
      remaining -= deduct;
    }

    if (remaining > 0) {
      throw StateError('สต็อกไม่พอในตำแหน่งนี้');
    }

    return movements;
  }

  Future<void> restoreMovements(List<StockMovement> movements) async {
    for (final movement in movements) {
      final batchId = movement.batchId;
      final delta = movement.quantityDelta;
      if (batchId == null || delta >= 0) {
        continue;
      }

      final restoreQty = -delta;
      final batch = await findById(batchId);
      if (batch == null) {
        continue;
      }

      await (update(
        productBatches,
      )..where((row) => row.id.equals(batchId))).write(
        ProductBatchesCompanion(
          quantity: Value(batch.quantity + restoreQty),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );
      await syncProductStockFromBatches(batch.productId);
    }
  }
}
