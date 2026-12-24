import 'dart:async';
import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:app_sync/app_sync.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/customer_group.dart';
import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/loyalty/loyalty_points.dart';
import '../../domain/repositories/customer_repository.dart';

@LazySingleton(as: CustomerRepository)
class CustomerRepositoryImpl implements CustomerRepository {
  CustomerRepositoryImpl(
    this._customerDao,
    this._syncOutboxDao,
    this._syncService,
  );

  final db.CustomerDao _customerDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final SyncService _syncService;
  final _uuid = const Uuid();

  @override
  Future<List<CartCustomerEntity>> searchActive(String query) async {
    final rows = await _customerDao.searchActive(query: query);
    return rows.map(_toEntity).toList();
  }

  @override
  Future<CartCustomerEntity?> findActiveByCode(String code) async {
    final row = await _customerDao.findActiveByCode(code);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<CartCustomerEntity?> findActiveById(String id) async {
    final row = await _customerDao.findById(id);
    if (row == null || !row.isActive) {
      return null;
    }
    return _toEntity(row);
  }

  CartCustomerEntity _toEntity(db.Customer row) => CartCustomerEntity(
    id: row.id,
    code: row.code,
    name: row.name,
    phone: row.phone,
    pointsBalance: row.pointsBalance,
    customerGroup: parseCustomerGroup(row.customerGroup),
  );

  @override
  Future<CartCustomerEntity> createQuick({
    required String name,
    required String phone,
  }) async {
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    if (trimmedName.isEmpty || trimmedPhone.isEmpty) {
      throw ArgumentError('ชื่อและเบอร์โทรจำเป็น');
    }

    final id = _uuid.v4();
    final now = DateTime.now();
    final code = 'TMP-${id.substring(0, 8).toUpperCase()}';
    await _customerDao.upsert(
      db.CustomersCompanion.insert(
        id: id,
        code: code,
        name: trimmedName,
        phone: trimmedPhone,
        createdAt: now,
        updatedAt: now,
        syncStatus: const Value('pending'),
      ),
    );
    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'customer',
      entityId: id,
      payload: jsonEncode({'customerId': id}),
    );
    return CartCustomerEntity(
      id: id,
      code: code,
      name: trimmedName,
      phone: trimmedPhone,
      pointsBalance: 0,
      customerGroup: 'general',
    );
  }

  @override
  Future<LoyaltyRules> getLoyaltyRules() async {
    final row = await _customerDao.getLoyaltySettings();
    if (row == null) return LoyaltyRules.defaults;
    return LoyaltyRules(
      earnEnabled: row.earnEnabled,
      earnBahtPerPoint: row.earnBahtPerPoint,
      redeemEnabled: row.redeemEnabled,
      redeemBahtPerPoint: row.redeemBahtPerPoint,
    );
  }

  @override
  Future<void> saveLoyaltyRules(LoyaltyRules rules) async {
    final now = DateTime.now();
    await _customerDao.upsertLoyaltySettings(
      db.LoyaltySettingsCompanion.insert(
        id: db.CustomerDao.loyaltySettingsRowId,
        earnEnabled: Value(rules.earnEnabled),
        earnBahtPerPoint: Value(rules.earnBahtPerPoint),
        redeemEnabled: Value(rules.redeemEnabled),
        redeemBahtPerPoint: Value(rules.redeemBahtPerPoint),
        updatedAt: Value(now),
        syncStatus: const Value('pending'),
      ),
    );
    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'loyalty_settings',
      entityId: db.CustomerDao.loyaltySettingsRowId,
      payload: jsonEncode({'id': db.CustomerDao.loyaltySettingsRowId}),
    );
    // Push to Firebase immediately so web picks up tablet settings without
    // waiting for a manual sync.
    unawaited(
      _syncService.syncEntityTypes(const [
        'loyalty_settings',
      ], bucketId: 'customers'),
    );
  }
}
