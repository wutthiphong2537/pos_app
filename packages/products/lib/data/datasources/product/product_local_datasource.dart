import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/product_entity.dart';
import '../../mappers/product_mapper.dart';

abstract interface class ProductLocalDataSource {
  Stream<List<ProductEntity>> watchProducts();

  Stream<List<ProductEntity>> watchActiveProducts();

  Future<ProductEntity?> getProductById(String id);

  Future<ProductEntity?> findByBarcode(String barcode);

  Future<ProductEntity?> findBySku(String sku);

  Future<ProductEntity?> findAnyByBarcode(String barcode);

  Future<ProductEntity?> findAnyBySku(String sku);

  Future<List<CategoryEntity>> getCategories();

  Future<CategoryEntity?> findCategoryByName(String name);

  Future<void> insertCategory(CategoryEntity category);

  Future<void> insertProduct(ProductEntity product);

  Future<void> updateProduct(ProductEntity product);

  Future<void> deactivateProduct(String id);

  Future<bool> existsBarcode(String barcode, {String? excludeId});

  Future<bool> existsSku(String sku, {String? excludeId});

  Future<List<ProductEntity>> getAllProducts({
    String? categoryId,
    bool includeInactive = true,
  });

  Future<void> enqueueProductSync(String productId);

  Future<void> replaceLocationAssignments({
    required String productId,
    required List<String> locationIds,
  });

  Future<void> enqueueProductImageSync(
    String productId, {
    required String action,
  });

  Future<void> enqueueCategorySync(String categoryId);
}

@LazySingleton(as: ProductLocalDataSource)
class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  ProductLocalDataSourceImpl(
    this._productDao,
    this._categoryDao,
    this._syncOutboxDao,
    this._batchDao,
    this._assignmentDao,
  );

  final db.ProductDao _productDao;
  final db.CategoryDao _categoryDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final db.ProductBatchDao _batchDao;
  final db.ProductLocationAssignmentDao _assignmentDao;
  final Uuid _uuid = const Uuid();

  @override
  Stream<List<ProductEntity>> watchProducts() {
    return _productDao.watchAll().asyncMap(_mapProductRows);
  }

  @override
  Stream<List<ProductEntity>> watchActiveProducts() {
    return _productDao.watchAllActive().asyncMap(_mapProductRows);
  }

  Future<List<ProductEntity>> _mapProductRows(List<db.Product> rows) async {
    final categories = await _categoryDao.getAll();
    final categoriesById = {for (final row in categories) row.id: row};
    final mapped = <ProductEntity>[];
    for (final row in rows) {
      mapped.add(await _mapSingleRow(row, categoriesById: categoriesById));
    }
    return mapped;
  }

  Future<ProductEntity> _mapSingleRow(
    db.Product row, {
    Map<String, db.Category>? categoriesById,
  }) async {
    final categories = categoriesById ?? {
      for (final category in await _categoryDao.getAll()) category.id: category,
    };
    DateTime? nearestExpiryDate;
    var expiryStatus = ProductExpiryStatus.none;
    if (row.tracksExpiry) {
      nearestExpiryDate = await _batchDao.nearestExpiryDate(row.id);
      final alertDays = row.expiryAlertDays ?? 7;
      expiryStatus = resolveExpiryStatus(
        tracksExpiry: true,
        nearestExpiryDate: nearestExpiryDate,
        hasExpiredStock: await _batchDao.hasExpiredStock(row.id),
        hasNearExpiryStock: await _batchDao.hasNearExpiryStock(row.id, alertDays),
      );
    }

    return mapProductRow(
      row,
      categoriesById: categories,
      nearestExpiryDate: nearestExpiryDate,
      expiryStatus: expiryStatus,
      allowedLocationIds: await _assignmentDao.locationIdsForProduct(row.id),
    );
  }

  @override
  Future<ProductEntity?> getProductById(String id) async {
    final row = await _productDao.findById(id);
    if (row == null) {
      return null;
    }

    return _mapSingleRow(row);
  }

  @override
  Future<ProductEntity?> findByBarcode(String barcode) async {
    final row = await _productDao.findByBarcode(barcode);
    if (row == null || !row.isActive) {
      return null;
    }

    return _mapSingleRow(row);
  }

  @override
  Future<ProductEntity?> findBySku(String sku) async {
    final row = await _productDao.findBySku(sku);
    if (row == null || !row.isActive) {
      return null;
    }

    return _mapSingleRow(row);
  }

  @override
  Future<ProductEntity?> findAnyByBarcode(String barcode) async {
    final row = await _productDao.findByBarcode(barcode);
    if (row == null) {
      return null;
    }

    return _mapSingleRow(row);
  }

  @override
  Future<ProductEntity?> findAnyBySku(String sku) async {
    final row = await _productDao.findBySku(sku);
    if (row == null) {
      return null;
    }

    return _mapSingleRow(row);
  }

  @override
  Future<List<CategoryEntity>> getCategories() async {
    final rows = await _categoryDao.getAll();
    return rows.map((row) => row.toEntity()).toList();
  }

  @override
  Future<CategoryEntity?> findCategoryByName(String name) =>
      _categoryDao.findByNameIgnoreCase(name).then(
            (row) async {
              if (row == null) {
                return null;
              }
              return row.toEntity(
                productCount: await _categoryDao.countProducts(row.id),
              );
            },
          );

  @override
  Future<void> insertCategory(CategoryEntity category) async {
    await _categoryDao.insertCategory(
      db.CategoriesCompanion.insert(
        id: category.id,
        name: category.name,
        createdAt: category.createdAt,
        updatedAt: category.updatedAt,
      ),
    );
    await enqueueCategorySync(category.id);
  }

  @override
  Future<void> insertProduct(ProductEntity product) async {
    await _productDao.insertProduct(_toCompanion(product));
    await enqueueProductSync(product.id);
  }

  @override
  Future<void> updateProduct(ProductEntity product) async {
    final row = await _productDao.findById(product.id);
    if (row == null) {
      return;
    }

    await _productDao.updateProduct(
      row.copyWith(
        barcode: Value(product.barcode),
        sku: Value(product.sku),
        name: product.name,
        categoryId: Value(product.categoryId),
        unit: product.unit,
        price: product.price,
        cost: Value(product.cost),
        stock: product.stock,
        isActive: product.isActive,
        isQuickKey: product.isQuickKey,
        isVatable: product.isVatable,
        earnsPoints: product.earnsPoints,
        tracksExpiry: product.tracksExpiry,
        expiryAlertDays: Value(product.expiryAlertDays),
        defaultShelfLifeDays: Value(product.defaultShelfLifeDays),
        primaryLocationId: Value(product.primaryLocationId),
        imageLocalPath: Value(product.imageLocalPath),
        imageStoragePath: Value(product.imageStoragePath),
        imageUrl: Value(product.imageUrl),
        imageUpdatedAt: Value(product.imageUpdatedAt),
        updatedAt: product.updatedAt,
        syncStatus: 'pending',
      ),
    );
    await enqueueProductSync(product.id);
  }

  @override
  Future<void> deactivateProduct(String id) async {
    await _productDao.setActive(id, isActive: false);
    await enqueueProductSync(id);
  }

  @override
  Future<void> enqueueProductSync(String productId) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'product',
      entityId: productId,
      payload: jsonEncode({'productId': productId}),
    );
  }

  @override
  Future<void> replaceLocationAssignments({
    required String productId,
    required List<String> locationIds,
  }) async {
    final result = await _assignmentDao.replaceForProduct(
      productId: productId,
      locationIds: locationIds,
    );

    for (final assignmentId in result.upsertedIds) {
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'product_location_assignment',
        entityId: assignmentId,
        payload: jsonEncode({
          'assignmentId': assignmentId,
          'action': 'upsert',
        }),
      );
    }

    for (final assignmentId in result.deletedIds) {
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'product_location_assignment',
        entityId: assignmentId,
        payload: jsonEncode({
          'assignmentId': assignmentId,
          'action': 'delete',
        }),
      );
    }
  }

  @override
  Future<void> enqueueProductImageSync(
    String productId, {
    required String action,
  }) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'product_image',
      entityId: productId,
      payload: jsonEncode({
        'productId': productId,
        'action': action,
      }),
    );
  }

  @override
  Future<void> enqueueCategorySync(String categoryId) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'category',
      entityId: categoryId,
      payload: jsonEncode({'categoryId': categoryId}),
    );
  }

  @override
  Future<bool> existsBarcode(String barcode, {String? excludeId}) async {
    final row = await _productDao.findByBarcode(barcode);
    if (row == null) {
      return false;
    }
    return row.id != excludeId;
  }

  @override
  Future<bool> existsSku(String sku, {String? excludeId}) async {
    final row = await _productDao.findBySku(sku);
    if (row == null) {
      return false;
    }
    return row.id != excludeId;
  }

  @override
  Future<List<ProductEntity>> getAllProducts({
    String? categoryId,
    bool includeInactive = true,
  }) async {
    final rows = await _productDao.getAll();
    final categories = await _categoryDao.getAll();
    final categoriesById = {for (final row in categories) row.id: row};

    final filtered = rows.where((row) {
      if (!includeInactive && !row.isActive) {
        return false;
      }
      if (categoryId != null && row.categoryId != categoryId) {
        return false;
      }
      return true;
    });
    final mapped = <ProductEntity>[];
    for (final row in filtered) {
      mapped.add(await _mapSingleRow(row, categoriesById: categoriesById));
    }
    return mapped;
  }

  db.ProductsCompanion _toCompanion(ProductEntity product) {
    return db.ProductsCompanion.insert(
      id: product.id,
      barcode: Value(product.barcode),
      sku: Value(product.sku),
      name: product.name,
      categoryId: Value(product.categoryId),
      unit: Value(product.unit),
      price: product.price,
      cost: Value(product.cost),
      stock: Value(product.stock),
      isActive: Value(product.isActive),
      isQuickKey: Value(product.isQuickKey),
      isVatable: Value(product.isVatable),
      earnsPoints: Value(product.earnsPoints),
      tracksExpiry: Value(product.tracksExpiry),
      expiryAlertDays: Value(product.expiryAlertDays),
      defaultShelfLifeDays: Value(product.defaultShelfLifeDays),
      primaryLocationId: Value(product.primaryLocationId),
      imageLocalPath: Value(product.imageLocalPath),
      imageStoragePath: Value(product.imageStoragePath),
      imageUrl: Value(product.imageUrl),
      imageUpdatedAt: Value(product.imageUpdatedAt),
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
      syncStatus: const Value('pending'),
    );
  }
}
