import 'dart:async';
import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/manual_discount/manual_discount_engine.dart';
import '../../domain/repositories/manual_discount_repository.dart';

@LazySingleton(as: ManualDiscountRepository)
class ManualDiscountRepositoryImpl implements ManualDiscountRepository {
  ManualDiscountRepositoryImpl(
    this._settingsDao,
    this._syncOutboxDao,
    this._syncService,
    this._cloudAccountService,
  );

  final db.ManualDiscountSettingsDao _settingsDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final SyncService _syncService;
  final CloudAccountService _cloudAccountService;
  final _uuid = const Uuid();

  @override
  Future<ManualDiscountRules> getRules() async {
    final row = await _settingsDao.getSettings();
    if (row == null) return ManualDiscountRules.defaults;
    return ManualDiscountRules(
      enabled: row.enabled,
      requireReason: row.requireReason,
      cashierMaxLineBaht: row.cashierMaxLine,
      cashierMaxBillBaht: row.cashierMaxBill,
      cashierMaxTotalBaht: row.cashierMaxTotal,
    );
  }

  @override
  Future<void> saveRules(ManualDiscountRules rules) async {
    if (rules.cashierMaxLineBaht < 0 ||
        rules.cashierMaxBillBaht < 0 ||
        rules.cashierMaxTotalBaht < 0) {
      throw const UnknownException(message: 'วงเงินลดมือต้องไม่ติดลบ');
    }
    if (rules.cashierMaxTotalBaht < rules.cashierMaxLineBaht ||
        rules.cashierMaxTotalBaht < rules.cashierMaxBillBaht) {
      throw const UnknownException(
        message: 'วงเงินรวมต่อบิลต้องไม่น้อยกว่าวงเงินรายชิ้นและท้ายบิล',
      );
    }
    final now = DateTime.now();
    await _settingsDao.upsertSettings(
      db.ManualDiscountSettingsCompanion.insert(
        id: db.ManualDiscountSettingsDao.settingsRowId,
        enabled: Value(rules.enabled),
        requireReason: Value(rules.requireReason),
        cashierMaxLine: Value(rules.cashierMaxLineBaht),
        cashierMaxBill: Value(rules.cashierMaxBillBaht),
        cashierMaxTotal: Value(rules.cashierMaxTotalBaht),
        updatedAt: Value(now),
        syncStatus: const Value('pending'),
      ),
    );
    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'manual_discount_settings',
      entityId: db.ManualDiscountSettingsDao.settingsRowId,
      payload: jsonEncode({'id': db.ManualDiscountSettingsDao.settingsRowId}),
    );
    unawaited(
      _syncService.syncEntityTypes(const [
        'manual_discount_settings',
      ], bucketId: 'customers'),
    );
  }

  @override
  Future<bool> currentSessionIsManager() async {
    final account =
        _cloudAccountService.currentAccount ??
        await _cloudAccountService.restoreSession();
    return account?.role == StaffRole.manager;
  }

  @override
  Future<ManualDiscountApproval> verifyManager({
    required String email,
    required String password,
  }) async {
    try {
      final account = await _cloudAccountService.verifyManagerCredentials(
        email: email,
        password: password,
      );
      return ManualDiscountApproval(
        uid: account.uid,
        displayName: account.displayName,
      );
    } on CloudAccountException catch (error) {
      throw UnknownException(message: error.message);
    }
  }
}
