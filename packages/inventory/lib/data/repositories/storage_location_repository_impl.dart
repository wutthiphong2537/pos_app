import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:common/common.dart';
import 'package:drift/drift.dart' show Value;
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/storage_location_entity.dart';
import '../../domain/repositories/storage_location_repository.dart';

@LazySingleton(as: StorageLocationRepository)
class StorageLocationRepositoryImpl implements StorageLocationRepository {
  StorageLocationRepositoryImpl(
    this._locationDao,
    this._syncOutboxDao,
  );

  final db.StorageLocationDao _locationDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final Uuid _uuid = const Uuid();

  @override
  Stream<List<StorageLocationEntity>> watchLocations() {
    return _locationDao.watchAll().asyncMap(_mapRows);
  }

  @override
  Future<List<StorageLocationEntity>> getActiveLocations() async {
    final rows = await _locationDao.getAllActive();
    return _mapRows(rows);
  }

  @override
  Future<List<StorageLocationEntity>> getLocations() async {
    final rows = await _locationDao.getAll();
    return _mapRows(rows);
  }

  @override
  Future<StorageLocationEntity?> getLocationById(String id) async {
    final row = await _locationDao.findById(id);
    if (row == null) {
      return null;
    }
    final stockRowCount = await _locationDao.countStockRows(id);
    return _toEntity(row, stockRowCount: stockRowCount);
  }

  @override
  Future<void> saveLocation(StorageLocationEntity location) async {
    final code = location.code.trim().toUpperCase();
    final name = location.name.trim();
    if (code.isEmpty) {
      throw const UnknownException(message: 'กรุณาระบุรหัสตำแหน่ง');
    }
    if (name.isEmpty) {
      throw const UnknownException(message: 'กรุณาระบุชื่อตำแหน่ง');
    }

    final duplicate = await _locationDao.findByCodeIgnoreCase(code);
    if (duplicate != null && duplicate.id != location.id) {
      throw const UnknownException(message: 'รหัสตำแหน่งนี้มีในระบบแล้ว');
    }

    final now = DateTime.now();
    final existing = await _locationDao.findById(location.id);
    if (existing == null) {
      await _locationDao.insertLocation(
        db.StorageLocationsCompanion.insert(
          id: location.id,
          code: code,
          name: name,
          zone: Value(location.zone?.trim()),
          sortOrder: Value(location.sortOrder),
          isActive: Value(location.isActive),
          createdAt: now,
          updatedAt: now,
        ),
      );
    } else {
      await _locationDao.updateLocation(
        existing.copyWith(
          code: code,
          name: name,
          zone: Value(location.zone?.trim()),
          sortOrder: location.sortOrder,
          isActive: location.isActive,
          updatedAt: now,
          syncStatus: 'pending',
        ),
      );
    }

    await _enqueueSync(location.id);
  }

  @override
  Future<void> deleteLocation(String id) async {
    final existing = await _locationDao.findById(id);
    if (existing == null) {
      return;
    }

    final stockRows = await _locationDao.countStockRows(id);
    if (stockRows > 0) {
      throw UnknownException(
        message: 'ไม่สามารถลบได้ — มีสต็อก $stockRows รายการในตำแหน่งนี้',
      );
    }

    await _locationDao.deleteLocation(id);
    await _enqueueSync(id, action: 'delete');
  }

  Future<List<StorageLocationEntity>> _mapRows(
    List<db.StorageLocation> rows,
  ) async {
    final entities = <StorageLocationEntity>[];
    for (final row in rows) {
      final stockRowCount = await _locationDao.countStockRows(row.id);
      entities.add(_toEntity(row, stockRowCount: stockRowCount));
    }
    return entities;
  }

  StorageLocationEntity _toEntity(
    db.StorageLocation row, {
    required int stockRowCount,
  }) =>
      StorageLocationEntity(
        id: row.id,
        code: row.code,
        name: row.name,
        zone: row.zone,
        sortOrder: row.sortOrder,
        isActive: row.isActive,
        stockRowCount: stockRowCount,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  Future<void> _enqueueSync(String locationId, {String action = 'upsert'}) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'storage_location',
      entityId: locationId,
      payload: jsonEncode({
        'locationId': locationId,
        'action': action,
      }),
    );
  }
}
