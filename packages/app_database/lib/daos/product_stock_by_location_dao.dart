import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../tables/product_stock_by_location.dart';
import '../tables/products.dart';
import '../tables/stock_movements.dart';
import '../tables/storage_locations.dart';
import 'storage_location_dao.dart';

part 'product_stock_by_location_dao.g.dart';

@DriftAccessor(
  tables: [ProductStockByLocation, Products, StorageLocations, StockMovements],
)
class ProductStockByLocationDao extends DatabaseAccessor<AppDatabase>
    with _$ProductStockByLocationDaoMixin {
  ProductStockByLocationDao(super.db);

  static const _uuid = Uuid();

  Future<ProductLocationStock?> findByProductAndLocation({
    required String productId,
    required String locationId,
  }) =>
      (select(productStockByLocation)..where(
            (row) =>
                row.productId.equals(productId) &
                row.locationId.equals(locationId),
          ))
          .getSingleOrNull();

  Future<int> sumQuantity(String productId) async {
    final sumExp = productStockByLocation.quantity.sum();
    final query = selectOnly(productStockByLocation)
      ..addColumns([sumExp])
      ..where(productStockByLocation.productId.equals(productId));
    final row = await query.getSingle();
    return row.read(sumExp) ?? 0;
  }

  Future<List<ProductLocationStock>> listForProduct(String productId) =>
      (select(productStockByLocation)
            ..where((row) => row.productId.equals(productId))
            ..orderBy([(row) => OrderingTerm.desc(row.quantity)]))
          .get();

  Future<List<ProductLocationStock>> getAllForPull() =>
      select(productStockByLocation).get();

  Future<String> adjustQuantity({
    required String productId,
    required String locationId,
    required int delta,
    bool allowNegative = false,
  }) async {
    if (delta == 0) {
      final existing = await findByProductAndLocation(
        productId: productId,
        locationId: locationId,
      );
      return existing?.id ?? '';
    }

    final now = DateTime.now();
    final existing = await findByProductAndLocation(
      productId: productId,
      locationId: locationId,
    );

    if (existing == null) {
      if (delta < 0 && !allowNegative) {
        throw StateError('สต็อกไม่พอในตำแหน่งนี้');
      }
      final id = _uuid.v4();
      await into(productStockByLocation).insert(
        ProductStockByLocationCompanion.insert(
          id: id,
          productId: productId,
          locationId: locationId,
          quantity: Value(delta),
          updatedAt: now,
          syncStatus: const Value('pending'),
        ),
      );
      await syncProductStockFromLocations(productId);
      return id;
    }

    final nextQty = existing.quantity + delta;
    if (nextQty < 0 && !allowNegative) {
      throw StateError('สต็อกไม่พอในตำแหน่งนี้');
    }

    await (update(
      productStockByLocation,
    )..where((row) => row.id.equals(existing.id))).write(
      ProductStockByLocationCompanion(
        quantity: Value(nextQty),
        updatedAt: Value(now),
        syncStatus: const Value('pending'),
      ),
    );
    await syncProductStockFromLocations(productId);
    return existing.id;
  }

  /// [fromRemote] rows already match the cloud, so the product is not queued
  /// as pending — a pending product skips every later pull of web edits.
  Future<void> syncProductStockFromLocations(
    String productId, {
    bool fromRemote = false,
  }) async {
    final product = await (select(
      products,
    )..where((row) => row.id.equals(productId))).getSingleOrNull();
    if (product == null || product.tracksExpiry) {
      return;
    }

    final total = await sumQuantity(productId);
    await (update(products)..where((row) => row.id.equals(productId))).write(
      ProductsCompanion(
        stock: Value(total),
        syncStatus: fromRemote ? const Value.absent() : const Value('pending'),
      ),
    );
  }

  /// Aligns per-location rows with [targetStock] (source: product master / sale).
  /// Adds surplus to [preferredLocationId]; removes deficit primary-first.
  Future<void> reconcileProductStock({
    required String productId,
    required int targetStock,
    String? preferredLocationId,
  }) async {
    if (targetStock < 0) {
      throw ArgumentError.value(targetStock, 'targetStock', 'must be >= 0');
    }

    final product = await (select(
      products,
    )..where((row) => row.id.equals(productId))).getSingleOrNull();
    if (product == null || product.tracksExpiry) {
      return;
    }

    final currentSum = await sumQuantity(productId);
    final delta = targetStock - currentSum;
    if (delta == 0) {
      return;
    }

    if (delta > 0) {
      final locationId = await _resolveLocationId(
        preferredLocationId ?? product.primaryLocationId,
      );
      await adjustQuantity(
        productId: productId,
        locationId: locationId,
        delta: delta,
      );
      return;
    }

    var remaining = -delta;
    final locations =
        await (select(storageLocations)
              ..where((row) => row.isActive.equals(true))
              ..orderBy([
                (row) => OrderingTerm.asc(row.sortOrder),
                (row) => OrderingTerm.asc(row.code),
              ]))
            .get();

    final preferred = preferredLocationId ?? product.primaryLocationId;
    final ordered = <StorageLocation>[];
    if (preferred != null) {
      ordered.addAll(locations.where((row) => row.id == preferred));
    }
    ordered.addAll(locations.where((row) => row.id != preferred));

    for (final location in ordered) {
      if (remaining <= 0) {
        break;
      }

      final row = await findByProductAndLocation(
        productId: productId,
        locationId: location.id,
      );
      if (row == null || row.quantity <= 0) {
        continue;
      }

      final remove = min(remaining, row.quantity);
      await adjustQuantity(
        productId: productId,
        locationId: location.id,
        delta: -remove,
      );
      remaining -= remove;
    }

    if (remaining > 0) {
      throw StateError('สต็อกไม่พอ');
    }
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

  Future<List<StockMovementsCompanion>> deductFromLocations({
    required String productId,
    required int quantity,
    String? primaryLocationId,
    required String referenceType,
    required String referenceId,
    required DateTime createdAt,
    String? note,
    bool allowNegative = false,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'must be positive');
    }

    final locations =
        await (select(storageLocations)
              ..where((row) => row.isActive.equals(true))
              ..orderBy([
                (row) => OrderingTerm.asc(row.sortOrder),
                (row) => OrderingTerm.asc(row.code),
              ]))
            .get();

    if (locations.isEmpty) {
      if (!allowNegative) {
        throw StateError('ยังไม่มีตำแหน่งจัดเก็บ — กรุณาตั้งค่าก่อน');
      }
      return [
        StockMovementsCompanion.insert(
          id: _uuid.v4(),
          productId: productId,
          quantityDelta: -quantity,
          referenceType: referenceType,
          referenceId: referenceId,
          note: Value(note),
          createdAt: createdAt,
        ),
      ];
    }

    final ordered = <StorageLocation>[];
    if (primaryLocationId != null) {
      final primary = locations
          .where((row) => row.id == primaryLocationId)
          .toList();
      ordered.addAll(primary);
    }
    ordered.addAll(locations.where((row) => row.id != primaryLocationId));

    var remaining = quantity;
    final movements = <StockMovementsCompanion>[];

    for (final location in ordered) {
      if (remaining <= 0) {
        break;
      }

      final row = await findByProductAndLocation(
        productId: productId,
        locationId: location.id,
      );
      if (row == null || row.quantity <= 0) {
        continue;
      }

      final deduct = min(remaining, row.quantity);
      await adjustQuantity(
        productId: productId,
        locationId: location.id,
        delta: -deduct,
      );

      movements.add(
        StockMovementsCompanion.insert(
          id: _uuid.v4(),
          productId: productId,
          quantityDelta: -deduct,
          referenceType: referenceType,
          referenceId: referenceId,
          locationId: Value(location.id),
          note: Value(note),
          createdAt: createdAt,
        ),
      );
      remaining -= deduct;
    }

    if (remaining > 0) {
      if (!allowNegative) {
        throw StateError('สต็อกไม่พอ');
      }

      final fallbackLocationId =
          await _tryResolveLocationId(primaryLocationId);
      if (fallbackLocationId != null) {
        await adjustQuantity(
          productId: productId,
          locationId: fallbackLocationId,
          delta: -remaining,
          allowNegative: true,
        );
        movements.add(
          StockMovementsCompanion.insert(
            id: _uuid.v4(),
            productId: productId,
            quantityDelta: -remaining,
            referenceType: referenceType,
            referenceId: referenceId,
            locationId: Value(fallbackLocationId),
            note: Value(note),
            createdAt: createdAt,
          ),
        );
      } else {
        movements.add(
          StockMovementsCompanion.insert(
            id: _uuid.v4(),
            productId: productId,
            quantityDelta: -remaining,
            referenceType: referenceType,
            referenceId: referenceId,
            note: Value(note),
            createdAt: createdAt,
          ),
        );
      }
    }

    return movements;
  }

  Future<void> restoreMovements(List<StockMovement> movements) async {
    for (final movement in movements) {
      final locationId = movement.locationId;
      final delta = movement.quantityDelta;
      if (locationId == null || delta >= 0) {
        continue;
      }

      await adjustQuantity(
        productId: movement.productId,
        locationId: locationId,
        delta: -delta,
      );
    }
  }

  Future<void> upsertFromRemote(ProductStockByLocationCompanion row) async {
    await into(productStockByLocation).insertOnConflictUpdate(row);
    await syncProductStockFromLocations(row.productId.value, fromRemote: true);
  }

  Future<void> markSynced(String id) async {
    await (update(
      productStockByLocation,
    )..where((row) => row.id.equals(id))).write(
      ProductStockByLocationCompanion(
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
