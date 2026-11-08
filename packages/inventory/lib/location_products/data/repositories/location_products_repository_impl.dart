import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/location_assigned_product_entity.dart';
import '../../domain/repositories/location_products_repository.dart';

@LazySingleton(as: LocationProductsRepository)
class LocationProductsRepositoryImpl implements LocationProductsRepository {
  LocationProductsRepositoryImpl(
    this._assignmentDao,
    this._productDao,
    this._syncOutboxDao,
  );

  final db.ProductLocationAssignmentDao _assignmentDao;
  final db.ProductDao _productDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final Uuid _uuid = const Uuid();

  @override
  Future<List<LocationAssignedProductEntity>> listAssignedProducts(
    String locationId,
  ) async {
    final rows = await _assignmentDao.listAssignedProducts(locationId);
    return rows
        .map(
          (row) => LocationAssignedProductEntity(
            productId: row.productId,
            name: row.name,
            barcode: row.barcode,
            sku: row.sku,
            isPrimary: row.isPrimary,
          ),
        )
        .toList();
  }

  @override
  Future<String?> resolveProductId(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final byBarcode = await _productDao.findByBarcode(trimmed);
    if (byBarcode != null && byBarcode.isActive) {
      return byBarcode.id;
    }

    final bySku = await _productDao.findBySku(trimmed);
    if (bySku != null && bySku.isActive) {
      return bySku.id;
    }

    final byName = await _productDao.searchByName(trimmed);
    final active = byName.where((row) => row.isActive).toList();
    if (active.isEmpty) {
      return null;
    }
    if (active.length > 1) {
      throw const UnknownException(
        message: 'พบหลายสินค้า กรุณาสแกนบาร์โค้ดหรือระบุให้ชัดขึ้น',
      );
    }
    return active.first.id;
  }

  @override
  Future<bool> addProduct({
    required String locationId,
    required String productId,
  }) async {
    final product = await _productDao.findById(productId);
    if (product == null || !product.isActive) {
      throw const UnknownException(message: 'ไม่พบสินค้า');
    }

    final existing = await _assignmentDao.findAssignment(
      productId: productId,
      locationId: locationId,
    );
    if (existing != null) {
      return false;
    }

    final assignmentId = await _assignmentDao.addAssignment(
      productId: productId,
      locationId: locationId,
    );
    await _enqueueAssignmentSync(assignmentId, action: 'upsert');

    if (product.primaryLocationId == null ||
        product.primaryLocationId!.isEmpty) {
      await _productDao.setPrimaryLocationId(
        productId: productId,
        locationId: locationId,
      );
      await _enqueueProductSync(productId);
    }

    return true;
  }

  @override
  Future<void> removeProduct({
    required String locationId,
    required String productId,
  }) async {
    final product = await _productDao.findById(productId);
    if (product == null) {
      return;
    }

    final deletedId = await _assignmentDao.removeAssignment(
      productId: productId,
      locationId: locationId,
    );
    if (deletedId == null) {
      return;
    }

    await _enqueueAssignmentSync(deletedId, action: 'delete');

    if (product.primaryLocationId == locationId) {
      await _productDao.setPrimaryLocationId(
        productId: productId,
        locationId: null,
      );
      await _enqueueProductSync(productId);
    }
  }

  Future<void> _enqueueAssignmentSync(
    String assignmentId, {
    required String action,
  }) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'product_location_assignment',
      entityId: assignmentId,
      payload: jsonEncode({
        'assignmentId': assignmentId,
        'action': action,
      }),
    );
  }

  Future<void> _enqueueProductSync(String productId) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'product',
      entityId: productId,
      payload: jsonEncode({'productId': productId}),
    );
  }
}
