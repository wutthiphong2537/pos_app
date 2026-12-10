import 'dart:async';
import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:app_sync/app_sync.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/money_service_order.dart';
import '../../domain/entities/money_service_settings.dart';
import '../../domain/entities/money_service_type.dart';
import '../../domain/money_service_fee_calculator.dart';
import '../../domain/repositories/money_service_repository.dart';
import '../models/money_service_settings_json.dart';

@LazySingleton(as: MoneyServiceRepository)
class MoneyServiceRepositoryImpl implements MoneyServiceRepository {
  MoneyServiceRepositoryImpl(
    this._moneyServiceDao,
    this._syncService,
  );

  final db.MoneyServiceDao _moneyServiceDao;
  final SyncService _syncService;
  final _uuid = const Uuid();

  @override
  Future<MoneyServiceSettings> getSettings({bool syncRemote = false}) async {
    if (syncRemote) {
      try {
        await _syncService.syncEntityTypes(
          const ['money_service_settings'],
          bucketId: 'moneyServices',
        );
      } on Object {
        // Offline / sync failure — fall through to local cache.
      }
    }
    final row = await _moneyServiceDao.getSettings();
    if (row == null) {
      return MoneyServiceSettings.defaults;
    }
    return MoneyServiceSettingsJson.parse(
      row.payloadJson,
      updatedAt: row.updatedAt,
    );
  }

  @override
  Future<MoneyServiceOrder> createOrder(CreateMoneyServiceOrderInput input) async {
    final settings = await getSettings();
    final rule = settings.ruleForType(input.type);
    if (!rule.enabled) {
      throw ArgumentError('บริการนี้ปิดใช้งานอยู่');
    }

    if (input.principalSatang <= 0) {
      throw ArgumentError('กรุณาระบุยอดเงิน');
    }

    if (input.type == MoneyServiceType.topup) {
      final phone = input.phone?.trim() ?? '';
      final carrierId = input.carrierId?.trim() ?? '';
      if (phone.isEmpty) {
        throw ArgumentError('กรุณาระบุเบอร์โทร');
      }
      if (carrierId.isEmpty) {
        throw ArgumentError('กรุณาเลือกค่ายมือถือ');
      }
    }

    if (input.type == MoneyServiceType.transfer) {
      final bankName = input.bankName?.trim() ?? '';
      final account = input.bankAccountNumber?.trim() ?? '';
      if (bankName.isEmpty) {
        throw ArgumentError('กรุณาระบุธนาคาร');
      }
      if (account.isEmpty) {
        throw ArgumentError('กรุณาระบุเลขบัญชี');
      }
    }

    final bankName = input.bankName?.trim();
    final bankAccountNumber = input.bankAccountNumber?.trim();

    final baseFeeSatang = calculateMoneyServiceFeeSatang(
      input.principalSatang,
      rule,
    );
    final feeDiscountSatang = input.feeDiscountSatang.clamp(0, baseFeeSatang);
    final feeSatang = applyMoneyServiceFeeDiscount(
      baseFeeSatang: baseFeeSatang,
      discountSatang: feeDiscountSatang,
    );
    final totalSatang = input.principalSatang + feeSatang;

    String? carrierName;
    if (input.carrierId != null && input.carrierId!.isNotEmpty) {
      for (final carrier in settings.carriers) {
        if (carrier.id == input.carrierId) {
          carrierName = carrier.name;
          break;
        }
      }
    }

    final id = _uuid.v4();
    final now = DateTime.now();
    final seq = await _moneyServiceDao.nextOrderSeq();
    final orderNo = db.MoneyServiceDao.formatOrderNo(seq);

    final orderCompanion = db.MoneyServiceOrdersCompanion.insert(
      id: id,
      orderNo: orderNo,
      orderSeq: seq,
      type: input.type.name,
      principalSatang: input.principalSatang,
      feeSatang: feeSatang,
      feeDiscountSatang: Value(feeDiscountSatang),
      totalSatang: totalSatang,
      paymentMethod: const Value('cash'),
      phone: Value(input.phone?.trim()),
      carrierId: Value(input.carrierId),
      carrierName: Value(carrierName),
      bankName: Value(
        bankName != null && bankName.isNotEmpty ? bankName : null,
      ),
      bankAccountNumber: Value(
        bankAccountNumber != null && bankAccountNumber.isNotEmpty
            ? bankAccountNumber
            : null,
      ),
      note: Value(input.note.trim()),
      status: const Value('confirmed'),
      cashierUid: Value(input.cashierUid),
      cashierName: Value(input.cashierName),
      createdAt: now,
      updatedAt: now,
      syncStatus: const Value('pending'),
    );

    final outboxEntry = db.SyncOutboxCompanion.insert(
      id: _uuid.v4(),
      entityType: 'money_service_order',
      entityId: id,
      payload: jsonEncode({'orderId': id}),
      createdAt: now,
    );

    await _moneyServiceDao.insertOrderWithOutbox(
      order: orderCompanion,
      outboxEntry: outboxEntry,
    );

    unawaited(
      _syncService.syncEntityTypes(
        const ['money_service_order'],
        bucketId: 'moneyServices',
      ),
    );

    return MoneyServiceOrder(
      id: id,
      orderNo: orderNo,
      orderSeq: seq,
      type: input.type,
      principalSatang: input.principalSatang,
      feeSatang: feeSatang,
      feeDiscountSatang: feeDiscountSatang,
      totalSatang: totalSatang,
      paymentMethod: 'cash',
      phone: input.phone?.trim(),
      carrierId: input.carrierId,
      carrierName: carrierName,
      bankName: bankName != null && bankName.isNotEmpty ? bankName : null,
      bankAccountNumber: bankAccountNumber != null && bankAccountNumber.isNotEmpty
          ? bankAccountNumber
          : null,
      note: input.note.trim(),
      status: 'confirmed',
      cashierUid: input.cashierUid,
      cashierName: input.cashierName,
      createdAt: now,
    );
  }

  @override
  Stream<List<MoneyServiceOrder>> watchOrdersForDay(DateTime day) {
    final from = DateTime(day.year, day.month, day.day);
    final to = from.add(const Duration(days: 1));
    return _moneyServiceDao
        .watchOrdersCreatedBetween(fromInclusive: from, toExclusive: to)
        .map(
          (rows) => [
            for (final row in rows) _mapOrder(row),
          ],
        );
  }

  MoneyServiceOrder _mapOrder(db.MoneyServiceOrder row) {
    return MoneyServiceOrder(
      id: row.id,
      orderNo: row.orderNo,
      orderSeq: row.orderSeq,
      type: MoneyServiceType.tryParse(row.type) ?? MoneyServiceType.topup,
      principalSatang: row.principalSatang,
      feeSatang: row.feeSatang,
      feeDiscountSatang: row.feeDiscountSatang,
      totalSatang: row.totalSatang,
      paymentMethod: row.paymentMethod,
      phone: row.phone,
      carrierId: row.carrierId,
      carrierName: row.carrierName,
      bankName: row.bankName,
      bankAccountNumber: row.bankAccountNumber,
      note: row.note,
      status: row.status,
      cashierUid: row.cashierUid,
      cashierName: row.cashierName,
      createdAt: row.createdAt,
    );
  }
}