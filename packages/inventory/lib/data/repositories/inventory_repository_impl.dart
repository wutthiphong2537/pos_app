import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:common/common.dart';
import 'package:drift/drift.dart' show Value;
import 'package:injectable/injectable.dart';
import 'package:products/products.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/inventory_product_entity.dart';
import '../../domain/entities/stock_adjustment_type.dart';
import '../../domain/repositories/inventory_repository.dart';

@LazySingleton(as: InventoryRepository)
class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(
    this._productDao,
    this._categoryDao,
    this._saleDao,
    this._syncOutboxDao,
    this._batchDao,
    this._storageLocationDao,
    this._stockByLocationDao,
  );

  final db.ProductDao _productDao;
  final db.CategoryDao _categoryDao;
  final db.SaleDao _saleDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final db.ProductBatchDao _batchDao;
  final db.StorageLocationDao _storageLocationDao;
  final db.ProductStockByLocationDao _stockByLocationDao;
  final Uuid _uuid = const Uuid();

  @override
  Stream<List<InventoryProductEntity>> watchProducts() {
    return _productDao.watchAllActive().asyncMap(_mapRows);
  }

  @override
  Future<void> adjustStock({
    required String productId,
    required StockAdjustmentType type,
    required int value,
    String? note,
    DateTime? expiryDate,
    String? locationId,
  }) async {
    final product = await _productDao.findById(productId);
    if (product == null) {
      throw Exception('ไม่พบสินค้า');
    }

    final resolvedLocationId = await _resolveLocationId(
      requestedLocationId: locationId,
      productPrimaryLocationId: product.primaryLocationId,
    );

    final now = DateTime.now();
    final movementId = _uuid.v4();
    final referenceType = switch (type) {
      StockAdjustmentType.receive => 'receive',
      StockAdjustmentType.adjust => 'adjust',
      StockAdjustmentType.count => 'count',
    };

    if (product.tracksExpiry) {
      await _adjustExpiryProduct(
        product: product,
        type: type,
        value: value,
        note: note,
        expiryDate: expiryDate,
        locationId: resolvedLocationId,
        movementId: movementId,
        referenceType: referenceType,
        now: now,
      );
    } else {
      await _adjustLocationProduct(
        product: product,
        type: type,
        value: value,
        note: note,
        locationId: resolvedLocationId,
        movementId: movementId,
        referenceType: referenceType,
        now: now,
      );
    }

    await _enqueueProductStockOnlySync(productId);
  }

  Future<String> _resolveLocationId({
    required String? requestedLocationId,
    required String? productPrimaryLocationId,
  }) async {
    if (requestedLocationId != null && requestedLocationId.isNotEmpty) {
      return requestedLocationId;
    }
    if (productPrimaryLocationId != null && productPrimaryLocationId.isNotEmpty) {
      return productPrimaryLocationId;
    }

    final locations = await _storageLocationDao.getAllActive();
    if (locations.isEmpty) {
      throw const UnknownException(
        message: 'ยังไม่มีตำแหน่งจัดเก็บ — กรุณาตั้งค่าก่อน',
      );
    }
    return locations.first.id;
  }

  Future<void> _adjustLocationProduct({
    required db.Product product,
    required StockAdjustmentType type,
    required int value,
    required String? note,
    required String locationId,
    required String movementId,
    required String referenceType,
    required DateTime now,
  }) async {
    final productId = product.id;

    switch (type) {
      case StockAdjustmentType.receive:
        if (value <= 0) {
          throw const UnknownException(message: 'จำนวนรับเข้าต้องมากกว่า 0');
        }
        final receiveRowId = await _stockByLocationDao.adjustQuantity(
          productId: productId,
          locationId: locationId,
          delta: value,
        );
        await _saleDao.recordStockMovement(
          movement: db.StockMovementsCompanion.insert(
            id: movementId,
            productId: productId,
            quantityDelta: value,
            referenceType: referenceType,
            referenceId: movementId,
            locationId: Value(locationId),
            note: Value(note),
            createdAt: now,
          ),
          adjustStock: false,
        );
        await _enqueueProductStockSync(receiveRowId);
      case StockAdjustmentType.adjust:
        if (value == 0) {
          return;
        }
        if (value > 0) {
          final adjustRowId = await _stockByLocationDao.adjustQuantity(
            productId: productId,
            locationId: locationId,
            delta: value,
          );
          await _saleDao.recordStockMovement(
            movement: db.StockMovementsCompanion.insert(
              id: movementId,
              productId: productId,
              quantityDelta: value,
              referenceType: referenceType,
              referenceId: movementId,
              locationId: Value(locationId),
              note: Value(note),
              createdAt: now,
            ),
            adjustStock: false,
          );
          await _enqueueProductStockSync(adjustRowId);
          return;
        }

        final movements = await _stockByLocationDao.deductFromLocations(
          productId: productId,
          quantity: -value,
          primaryLocationId: locationId,
          referenceType: referenceType,
          referenceId: movementId,
          createdAt: now,
          note: note,
        );
        for (final movement in movements) {
          await _saleDao.insertStockMovement(movement);
          final rowId = movement.locationId.value;
          if (rowId != null) {
            final stockRow = await _stockByLocationDao.findByProductAndLocation(
              productId: productId,
              locationId: rowId,
            );
            if (stockRow != null) {
              await _enqueueProductStockSync(stockRow.id);
            }
          }
        }
      case StockAdjustmentType.count:
        final currentAtLocation = await _stockByLocationDao
                .findByProductAndLocation(
                  productId: productId,
                  locationId: locationId,
                )
                .then((row) => row?.quantity ?? 0);
        final delta = value - currentAtLocation;
        if (delta == 0) {
          return;
        }
        if (delta > 0) {
          final countRowId = await _stockByLocationDao.adjustQuantity(
            productId: productId,
            locationId: locationId,
            delta: delta,
          );
          await _saleDao.recordStockMovement(
            movement: db.StockMovementsCompanion.insert(
              id: movementId,
              productId: productId,
              quantityDelta: delta,
              referenceType: referenceType,
              referenceId: movementId,
              locationId: Value(locationId),
              note: Value(note),
              createdAt: now,
            ),
            adjustStock: false,
          );
          await _enqueueProductStockSync(countRowId);
          return;
        }

        final countMovements = await _stockByLocationDao.deductFromLocations(
          productId: productId,
          quantity: -delta,
          primaryLocationId: locationId,
          referenceType: referenceType,
          referenceId: movementId,
          createdAt: now,
          note: note,
        );
        for (final movement in countMovements) {
          await _saleDao.insertStockMovement(movement);
          final rowId = movement.locationId.value;
          if (rowId != null) {
            final stockRow = await _stockByLocationDao.findByProductAndLocation(
              productId: productId,
              locationId: rowId,
            );
            if (stockRow != null) {
              await _enqueueProductStockSync(stockRow.id);
            }
          }
        }
    }
  }

  Future<void> _adjustExpiryProduct({
    required db.Product product,
    required StockAdjustmentType type,
    required int value,
    required String? note,
    required DateTime? expiryDate,
    required String locationId,
    required String movementId,
    required String referenceType,
    required DateTime now,
  }) async {
    final productId = product.id;

    switch (type) {
      case StockAdjustmentType.receive:
        if (value <= 0) {
          throw const UnknownException(message: 'จำนวนรับเข้าต้องมากกว่า 0');
        }
        if (expiryDate == null) {
          throw const UnknownException(message: 'กรุณาระบุวันหมดอายุ');
        }
        final batchId = await _batchDao.addBatch(
          productId: productId,
          quantity: value,
          expiryDate: expiryDate,
          locationId: locationId,
        );
        await _saleDao.insertStockMovement(
          db.StockMovementsCompanion.insert(
            id: movementId,
            productId: productId,
            quantityDelta: value,
            referenceType: referenceType,
            referenceId: movementId,
            batchId: Value(batchId),
            locationId: Value(locationId),
            note: Value(note),
            createdAt: now,
          ),
        );
        await _enqueueBatchSync(batchId);
      case StockAdjustmentType.adjust:
        if (value == 0) {
          return;
        }
        if (value > 0) {
          if (expiryDate == null) {
            throw const UnknownException(message: 'กรุณาระบุวันหมดอายุ');
          }
          final batchId = await _batchDao.addBatch(
            productId: productId,
            quantity: value,
            expiryDate: expiryDate,
            locationId: locationId,
          );
          await _saleDao.insertStockMovement(
            db.StockMovementsCompanion.insert(
              id: movementId,
              productId: productId,
              quantityDelta: value,
              referenceType: referenceType,
              referenceId: movementId,
              batchId: Value(batchId),
              locationId: Value(locationId),
              note: Value(note),
              createdAt: now,
            ),
          );
          await _enqueueBatchSync(batchId);
          return;
        }

        final movements = await _batchDao.deductFifoMovements(
          productId: productId,
          quantity: -value,
          referenceType: referenceType,
          referenceId: movementId,
          createdAt: now,
          note: note,
        );
        for (final movement in movements) {
          await _saleDao.insertStockMovement(movement);
          final batchId = movement.batchId.value;
          if (batchId != null) {
            await _enqueueBatchSync(batchId);
          }
        }
        await _saleDao.adjustProductStock(productId, value);
      case StockAdjustmentType.count:
        final currentAtLocation = await _batchDao.sumQuantityAtLocation(
          productId: productId,
          locationId: locationId,
        );
        final delta = value - currentAtLocation;
        if (delta == 0) {
          return;
        }
        if (delta > 0) {
          if (expiryDate == null) {
            throw const UnknownException(message: 'กรุณาระบุวันหมดอายุ');
          }
          final batchId = await _batchDao.addBatch(
            productId: productId,
            quantity: delta,
            expiryDate: expiryDate,
            locationId: locationId,
          );
          await _saleDao.insertStockMovement(
            db.StockMovementsCompanion.insert(
              id: movementId,
              productId: productId,
              quantityDelta: delta,
              referenceType: referenceType,
              referenceId: movementId,
              batchId: Value(batchId),
              locationId: Value(locationId),
              note: Value(note),
              createdAt: now,
            ),
          );
          await _enqueueBatchSync(batchId);
          return;
        }

        final countMovements = await _batchDao.deductFifoAtLocation(
          productId: productId,
          locationId: locationId,
          quantity: -delta,
          referenceType: referenceType,
          referenceId: movementId,
          createdAt: now,
          note: note,
        );
        for (final movement in countMovements) {
          await _saleDao.insertStockMovement(movement);
          final batchId = movement.batchId.value;
          if (batchId != null) {
            await _enqueueBatchSync(batchId);
          }
        }
        await _saleDao.adjustProductStock(productId, delta);
    }
  }

  Future<void> _enqueueProductStockOnlySync(String productId) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'product_stock',
      entityId: productId,
      payload: jsonEncode({'productId': productId}),
    );
  }

  Future<void> _enqueueBatchSync(String batchId) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'product_batch',
      entityId: batchId,
      payload: jsonEncode({'batchId': batchId}),
    );
  }

  Future<void> _enqueueProductStockSync(String rowId) async {
    if (rowId.isEmpty) {
      return;
    }
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'product_stock_by_location',
      entityId: rowId,
      payload: jsonEncode({'rowId': rowId}),
    );
  }

  Future<List<InventoryProductEntity>> _mapRows(List<db.Product> rows) async {
    final categories = await _categoryDao.getAll();
    final categoriesById = {for (final row in categories) row.id: row.name};
    final locations = await _storageLocationDao.getAll();
    final locationsById = {for (final row in locations) row.id: row};

    final mapped = <InventoryProductEntity>[];
    for (final row in rows) {
      DateTime? nearestExpiryDate;
      var expiryStatus = ProductExpiryStatus.none;
      if (row.tracksExpiry) {
        nearestExpiryDate = await _batchDao.nearestExpiryDate(row.id);
        final alertDays = row.expiryAlertDays ?? 7;
        expiryStatus = resolveExpiryStatus(
          tracksExpiry: true,
          nearestExpiryDate: nearestExpiryDate,
          hasExpiredStock: await _batchDao.hasExpiredStock(row.id),
          hasNearExpiryStock:
              await _batchDao.hasNearExpiryStock(row.id, alertDays),
        );
      }

      final primaryLocation = row.primaryLocationId == null
          ? null
          : locationsById[row.primaryLocationId];

      mapped.add(
        InventoryProductEntity(
          id: row.id,
          name: row.name,
          barcode: row.barcode,
          stock: row.stock,
          minStock: 5,
          tracksExpiry: row.tracksExpiry,
          categoryName: row.categoryId == null
              ? null
              : categoriesById[row.categoryId],
          nearestExpiryDate: nearestExpiryDate,
          expiryStatus: expiryStatus,
          primaryLocationCode: primaryLocation?.code,
          primaryLocationName: primaryLocation?.name,
        ),
      );
    }
    return mapped;
  }
}
