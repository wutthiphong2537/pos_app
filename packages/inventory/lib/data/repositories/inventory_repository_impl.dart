import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:injectable/injectable.dart';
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
  );

  final db.ProductDao _productDao;
  final db.CategoryDao _categoryDao;
  final db.SaleDao _saleDao;
  final db.SyncOutboxDao _syncOutboxDao;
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
  }) async {
    final product = await _productDao.findById(productId);
    if (product == null) {
      throw Exception('ไม่พบสินค้า');
    }

    final delta = switch (type) {
      StockAdjustmentType.receive => value,
      StockAdjustmentType.adjust => value,
      StockAdjustmentType.count => value - product.stock,
    };

    if (delta == 0) {
      return;
    }

    final now = DateTime.now();
    final movementId = _uuid.v4();
    final referenceType = switch (type) {
      StockAdjustmentType.receive => 'receive',
      StockAdjustmentType.adjust => 'adjust',
      StockAdjustmentType.count => 'count',
    };

    await _saleDao.recordStockMovement(
      movement: db.StockMovementsCompanion.insert(
        id: movementId,
        productId: productId,
        quantityDelta: delta,
        referenceType: referenceType,
        referenceId: movementId,
        createdAt: now,
      ),
    );

    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'product',
      entityId: productId,
      payload: jsonEncode({'productId': productId}),
    );
  }

  Future<List<InventoryProductEntity>> _mapRows(List<db.Product> rows) async {
    final categories = await _categoryDao.getAll();
    final categoriesById = {for (final row in categories) row.id: row.name};

    return rows
        .map(
          (row) => InventoryProductEntity(
            id: row.id,
            name: row.name,
            barcode: row.barcode,
            stock: row.stock,
            minStock: 5,
            categoryName: row.categoryId == null
                ? null
                : categoriesById[row.categoryId!],
          ),
        )
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }
}
