import 'dart:async';

import 'package:app_database/app_database.dart' as db;
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product/product_local_datasource.dart';
import '../storage/product_image_storage.dart';

@LazySingleton(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(
    this._localDataSource,
    this._imageStorage,
    this._batchDao,
    this._storageLocationDao,
    this._stockByLocationDao,
    this._syncService,
  );

  final ProductLocalDataSource _localDataSource;
  final ProductImageStorage _imageStorage;
  final db.ProductBatchDao _batchDao;
  final db.StorageLocationDao _storageLocationDao;
  final db.ProductStockByLocationDao _stockByLocationDao;
  final SyncService _syncService;
  final Uuid _uuid = const Uuid();

  @override
  Stream<List<ProductEntity>> watchProducts() => _localDataSource.watchProducts();

  @override
  Stream<List<ProductEntity>> watchActiveProducts() =>
      _localDataSource.watchActiveProducts();

  @override
  Future<ProductEntity?> getProductById(String id) =>
      _localDataSource.getProductById(id);

  @override
  Future<ProductEntity?> findByBarcode(String barcode) =>
      _localDataSource.findByBarcode(barcode);

  @override
  Future<ProductEntity?> findBySku(String sku) =>
      _localDataSource.findBySku(sku);

  @override
  Future<List<CategoryEntity>> getCategories() => _localDataSource.getCategories();

  @override
  Future<String?> resolveCategoryId(String? categoryName) async {
    final trimmed = categoryName?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }

    final existing = await _localDataSource.findCategoryByName(trimmed);
    if (existing != null) {
      return existing.id;
    }

    final now = DateTime.now();
    final category = CategoryEntity(
      id: _uuid.v4(),
      name: trimmed,
      createdAt: now,
      updatedAt: now,
    );
    await _localDataSource.insertCategory(category);
    return category.id;
  }

  @override
  Future<void> saveProduct(
    ProductEntity product, {
    String? pendingImagePath,
    bool removeImage = false,
  }) async {
    _validate(product);

    final barcode = product.barcode?.trim();
    final sku = product.sku?.trim();
    if ((barcode == null || barcode.isEmpty) && (sku == null || sku.isEmpty)) {
      throw const UnknownException(message: 'ต้องระบุบาร์โค้ดหรือ SKU อย่างน้อย 1 รายการ');
    }

    if (barcode != null && barcode.isNotEmpty) {
      final exists = await _localDataSource.existsBarcode(
        barcode,
        excludeId: product.id,
      );
      if (exists) {
        throw const UnknownException(message: 'บาร์โค้ดนี้มีในระบบแล้ว');
      }
    }

    if (sku != null && sku.isNotEmpty) {
      final exists = await _localDataSource.existsSku(
        sku,
        excludeId: product.id,
      );
      if (exists) {
        throw const UnknownException(message: 'SKU นี้มีในระบบแล้ว');
      }
    }

    final categoryId = product.categoryId ??
        await resolveCategoryId(product.categoryName);
    final now = DateTime.now();
    final existing = await _localDataSource.getProductById(product.id);

    final normalizedBarcode =
        (barcode == null || barcode.isEmpty) ? null : barcode;
    final normalizedSku = (sku == null || sku.isEmpty) ? null : sku;

    var imageLocalPath = existing?.imageLocalPath;
    var imageUpdatedAt = existing?.imageUpdatedAt;

    if (removeImage) {
      await _imageStorage.deleteIfExists(imageLocalPath);
      imageLocalPath = null;
      imageUpdatedAt = null;
    } else if (pendingImagePath != null) {
      await _imageStorage.deleteIfExists(imageLocalPath);
      imageLocalPath = await _imageStorage.persistFromSource(
        productId: product.id,
        sourcePath: pendingImagePath,
      );
      imageUpdatedAt = now;
    }

    final normalized = ProductEntity(
      id: product.id,
      barcode: normalizedBarcode,
      sku: normalizedSku,
      name: product.name.trim(),
      categoryId: categoryId,
      categoryName: product.categoryName?.trim(),
      unit: product.unit.trim().isEmpty ? 'ชิ้น' : product.unit.trim(),
      price: product.price,
      cost: product.cost,
      stock: product.tracksExpiry
          ? (existing?.stock ?? 0)
          : product.stock,
      isActive: product.isActive,
      isQuickKey: product.isQuickKey,
      isVatable: existing?.isVatable ?? product.isVatable,
      earnsPoints: product.earnsPoints,
      tracksExpiry: product.tracksExpiry,
      expiryAlertDays: product.tracksExpiry ? (product.expiryAlertDays ?? 7) : null,
      defaultShelfLifeDays: product.defaultShelfLifeDays,
      primaryLocationId: product.primaryLocationId,
      allowedLocationIds: _normalizeAllowedLocationIds(
        allowedLocationIds: product.allowedLocationIds,
        primaryLocationId: product.primaryLocationId,
      ),
      imageLocalPath: imageLocalPath,
      imageStoragePath: existing?.imageStoragePath,
      imageUrl: existing?.imageUrl,
      imageUpdatedAt: imageUpdatedAt,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    if (existing == null) {
      await _localDataSource.insertProduct(normalized);
    } else {
      await _localDataSource.updateProduct(normalized);
    }

    await _localDataSource.replaceLocationAssignments(
      productId: normalized.id,
      locationIds: normalized.allowedLocationIds,
    );

    if (normalized.tracksExpiry) {
      final locationId = normalized.primaryLocationId ??
          await _storageLocationDao.ensureDefaultLocation();
      await _batchDao.reconcileProductStock(
        productId: normalized.id,
        targetStock: normalized.stock,
        preferredLocationId: locationId,
        defaultShelfLifeDays: normalized.defaultShelfLifeDays ?? 7,
      );
    } else {
      await _stockByLocationDao.reconcileProductStock(
        productId: normalized.id,
        targetStock: normalized.stock,
        preferredLocationId: normalized.primaryLocationId,
      );
    }

    if (removeImage) {
      await _localDataSource.enqueueProductImageSync(
        product.id,
        action: 'delete',
      );
    } else if (pendingImagePath != null) {
      await _localDataSource.enqueueProductImageSync(
        product.id,
        action: 'upload',
      );
    }

    // Push product changes to Firebase immediately (non-blocking) without
    // requiring a manual sync press. Offline saves remain pending in outbox.
    final syncTypes = <String>['product'];
    if (removeImage || pendingImagePath != null) {
      syncTypes.add('product_image');
    }
    unawaited(
      _syncService.syncEntityTypes(
        syncTypes,
        bucketId: 'products',
      ),
    );
  }

  @override
  Future<void> deactivateProduct(String id) async {
    await _localDataSource.deactivateProduct(id);
    unawaited(
      _syncService.syncEntityTypes(
        const ['product'],
        bucketId: 'products',
      ),
    );
  }

  @override
  Future<List<ProductEntity>> getProductsForExport({
    String? categoryId,
    bool includeInactive = true,
  }) =>
      _localDataSource.getAllProducts(
        categoryId: categoryId,
        includeInactive: includeInactive,
      );

  List<String> _normalizeAllowedLocationIds({
    required List<String> allowedLocationIds,
    required String? primaryLocationId,
  }) {
    final unique = <String>{};
    for (final id in allowedLocationIds) {
      final trimmed = id.trim();
      if (trimmed.isNotEmpty) {
        unique.add(trimmed);
      }
    }
    final primary = primaryLocationId?.trim();
    if (unique.isEmpty && primary != null && primary.isNotEmpty) {
      unique.add(primary);
    }
    return unique.toList();
  }

  void _validate(ProductEntity product) {
    if (product.name.trim().isEmpty) {
      throw const UnknownException(message: 'กรุณาระบุชื่อสินค้า');
    }
    if (product.price < 0) {
      throw const UnknownException(message: 'ราคาต้องไม่ต่ำกว่า 0');
    }
    if (product.stock < 0) {
      throw const UnknownException(message: 'สต็อกต้องไม่ต่ำกว่า 0');
    }
    if (product.cost != null && product.cost! < 0) {
      throw const UnknownException(message: 'ต้นทุนต้องไม่ต่ำกว่า 0');
    }

    final allowed = product.allowedLocationIds.toSet();
    final primary = product.primaryLocationId;
    if (allowed.isNotEmpty) {
      if (primary == null || primary.isEmpty) {
        throw const UnknownException(
          message: 'กรุณาเลือกตำแหน่งหลักจากตำแหน่งที่อนุญาต',
        );
      }
      if (!allowed.contains(primary)) {
        throw const UnknownException(
          message: 'ตำแหน่งหลักต้องอยู่ในรายการตำแหน่งที่อนุญาต',
        );
      }
    }
  }
}
