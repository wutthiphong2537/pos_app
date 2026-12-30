import 'dart:async';
import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:app_sync/app_sync.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/customer_group.dart';
import '../../domain/entities/member_dashboard_entity.dart';
import '../../domain/entities/member_entity.dart';
import '../../domain/entities/member_point_ledger_entity.dart';
import '../../domain/entities/member_sale_entity.dart';
import '../../domain/entities/member_stamp_card_entity.dart';
import '../../domain/member_save_exception.dart';
import '../../domain/repositories/member_repository.dart';
import '../../domain/save_member_input.dart';
import '../datasources/member_remote_datasource.dart';

@LazySingleton(as: MemberRepository)
class MemberRepositoryImpl implements MemberRepository {
  MemberRepositoryImpl(
    this._customerDao,
    this._saleDao,
    this._laundryDao,
    this._syncOutboxDao,
    this._remote,
    this._laundryCloud,
    this._syncService,
  );

  final db.CustomerDao _customerDao;
  final db.SaleDao _saleDao;
  final db.LaundryDao _laundryDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final MemberRemoteDataSource _remote;
  final LaundryCloudService _laundryCloud;
  final SyncService _syncService;
  final _uuid = const Uuid();

  @override
  Future<List<MemberEntity>> searchMembers(String query) async {
    final rows = await _customerDao.searchMembers(query: query);
    return rows.map(_toMember).toList();
  }

  @override
  Future<MemberDashboardEntity?> loadDashboard(String customerId) async {
    final row = await _customerDao.findById(customerId);
    if (row == null) return null;

    try {
      await Future.wait([
        _laundryCloud.pullServices(),
        _laundryCloud.pullCards(customerId),
      ]);
    } on Object {
      // Keep the last cached stamp cards when offline.
    }

    final localSales = await _saleDao.listByCustomerId(customerId);
    final salesById = <String, MemberSaleEntity>{};
    for (final sale in localSales) {
      salesById[sale.id] = await _fromLocalSale(sale);
    }

    var historyFromCloud = false;
    var ledger = const <MemberPointLedgerEntity>[];
    try {
      final remoteSales = await _remote.salesForCustomer(customerId);
      for (final doc in remoteSales) {
        salesById[doc.id] = _fromRemoteSale(doc.id, doc.data());
      }
      final remoteLedger = await _remote.ledgerForCustomer(customerId);
      ledger = remoteLedger.map(_fromLedger).toList()
        ..sort((a, b) {
          final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bTime.compareTo(aTime);
        });
      historyFromCloud = true;
    } on Object {
      historyFromCloud = false;
    }

    final sales = salesById.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return MemberDashboardEntity(
      member: _toMember(row),
      sales: sales,
      purchases: summarizeMemberPurchases(sales),
      ledger: ledger,
      points: summarizeMemberPoints(ledger),
      stampCards: await _stampCards(customerId),
      historyFromCloud: historyFromCloud,
    );
  }

  @override
  Future<String> saveMember(SaveMemberInput input) async {
    final message = validateSaveMemberInput(input);
    if (message != null) throw MemberSaveException(message);

    final name = input.name.trim();
    final phone = input.phone.trim();
    final email = input.email.trim();
    final note = input.note.trim();
    final group = parseCustomerGroup(input.customerGroup);
    final existingRows = await _customerDao.listAll();
    final phoneTaken = existingRows.any(
      (row) => row.phone.trim() == phone && row.id != input.id,
    );
    if (phoneTaken) throw const MemberSaveException('เบอร์นี้มีสมาชิกแล้ว');

    final now = DateTime.now();
    final isNew = input.id == null || input.id!.isEmpty;
    final id = isNew ? _uuid.v4() : input.id!;
    final existing = isNew ? null : await _customerDao.findById(id);
    if (!isNew && existing == null) {
      throw const MemberSaveException('ไม่พบสมาชิกนี้แล้ว');
    }

    final previousPoints = existing?.pointsBalance ?? 0;
    final nextPoints = input.pointsBalance;
    await _customerDao.upsert(
      db.CustomersCompanion(
        id: Value(id),
        code: Value(
          existing?.code ?? 'TMP-${id.substring(0, 8).toUpperCase()}',
        ),
        name: Value(name),
        phone: Value(phone),
        email: Value(email.isEmpty ? null : email),
        note: Value(note),
        isActive: Value(input.isActive),
        pointsBalance: Value(nextPoints),
        customerGroup: Value(group),
        createdAt: Value(existing?.createdAt ?? now),
        updatedAt: Value(now),
        syncStatus: const Value('pending'),
      ),
    );
    await _enqueueCustomer(id);

    final delta = isNew ? nextPoints : nextPoints - previousPoints;
    if (delta != 0) {
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'customer_points',
        entityId: id,
        payload: jsonEncode({
          'customerId': id,
          'delta': delta,
          'reason': isNew ? 'opening' : 'manual_adjust',
          'applyDelta': !isNew,
        }),
      );
    }

    _pushMemberChanges();
    return id;
  }

  @override
  Future<void> setMemberActive({
    required String id,
    required bool isActive,
  }) async {
    final existing = await _customerDao.findById(id);
    if (existing == null) {
      throw const MemberSaveException('ไม่พบสมาชิกนี้แล้ว');
    }
    await _customerDao.upsert(
      db.CustomersCompanion(
        id: Value(existing.id),
        code: Value(existing.code),
        name: Value(existing.name),
        phone: Value(existing.phone),
        email: Value(existing.email),
        note: Value(existing.note),
        isActive: Value(isActive),
        pointsBalance: Value(existing.pointsBalance),
        customerGroup: Value(existing.customerGroup),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    await _enqueueCustomer(id);
    _pushMemberChanges();
  }

  Future<void> _enqueueCustomer(String id) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'customer',
      entityId: id,
      payload: jsonEncode({'customerId': id}),
    );
  }

  void _pushMemberChanges() {
    unawaited(
      _syncService.syncEntityTypes(const [
        'customer',
        'customer_points',
      ], bucketId: 'customers'),
    );
  }

  MemberEntity _toMember(db.Customer row) => MemberEntity(
    id: row.id,
    code: row.code,
    name: row.name,
    phone: row.phone,
    email: row.email,
    note: row.note,
    isActive: row.isActive,
    pointsBalance: row.pointsBalance,
    customerGroup: parseCustomerGroup(row.customerGroup),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  Future<MemberSaleEntity> _fromLocalSale(db.Sale sale) async {
    final items = await _saleDao.getItemsForSale(sale.id);
    return MemberSaleEntity(
      id: sale.id,
      receiptNo: sale.receiptNo,
      totalAmount: sale.totalAmount,
      subtotalAmount: sale.subtotalAmount,
      promoDiscount: sale.promoDiscount,
      couponDiscount: sale.couponDiscount,
      manualDiscount: sale.manualDiscount,
      pointsDiscount: sale.pointsDiscount,
      pointsEarned: sale.pointsEarned,
      pointsRedeemed: sale.pointsRedeemed,
      paymentMethod: sale.paymentMethod,
      status: sale.status,
      createdAt: sale.createdAt,
      couponCode: sale.couponCode,
      couponName: sale.couponName,
      items: [
        for (final item in items)
          MemberSaleItemEntity(
            productName: item.productName,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            subtotal: item.subtotal,
          ),
      ],
    );
  }

  MemberSaleEntity _fromRemoteSale(String id, Map<String, dynamic> data) {
    final rawItems = data['items'];
    final items = <MemberSaleItemEntity>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is! Map) continue;
        items.add(
          MemberSaleItemEntity(
            productName:
                (item['productName'] as String?)?.trim().isNotEmpty == true
                ? (item['productName'] as String).trim()
                : 'สินค้า',
            quantity: (item['quantity'] as num?)?.toInt() ?? 0,
            unitPrice: (item['unitPrice'] as num?)?.toDouble() ?? 0,
            subtotal: (item['subtotal'] as num?)?.toDouble() ?? 0,
          ),
        );
      }
    }
    return MemberSaleEntity(
      id: id,
      receiptNo: data['receiptNo'] as String?,
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0,
      subtotalAmount: (data['subtotalAmount'] as num?)?.toDouble() ?? 0,
      promoDiscount: (data['promoDiscount'] as num?)?.toDouble() ?? 0,
      couponDiscount: (data['couponDiscount'] as num?)?.toDouble() ?? 0,
      manualDiscount: (data['manualDiscount'] as num?)?.toDouble() ?? 0,
      pointsDiscount: (data['pointsDiscount'] as num?)?.toDouble() ?? 0,
      pointsEarned: (data['pointsEarned'] as num?)?.toInt() ?? 0,
      pointsRedeemed: (data['pointsRedeemed'] as num?)?.toInt() ?? 0,
      paymentMethod: data['paymentMethod'] as String? ?? 'cash',
      status: data['status'] as String? ?? 'completed',
      createdAt:
          _readDate(data['createdAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      couponCode: data['couponCode'] as String?,
      couponName: data['couponName'] as String?,
      items: items,
    );
  }

  MemberPointLedgerEntity _fromLedger(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return MemberPointLedgerEntity(
      id: doc.id,
      delta: (data['delta'] as num?)?.toInt() ?? 0,
      balanceAfter: (data['balanceAfter'] as num?)?.toInt(),
      reason: data['reason'] as String? ?? 'manual_adjust',
      saleId: data['saleId'] as String?,
      source: data['source'] as String? ?? 'tablet',
      createdAt: _readDate(data['createdAt']),
    );
  }

  Future<List<MemberStampCardEntity>> _stampCards(String customerId) async {
    final services = await _laundryDao.listServices();
    final cards = await _laundryDao.listCards(customerId);
    final byId = {for (final card in cards) card.productId: card};
    final serviceById = {
      for (final service in services) service.productId: service,
    };
    final ids = {
      ...services.where((row) => row.enabled).map((row) => row.productId),
      ...byId.keys.where(serviceById.containsKey),
    };
    final result = <MemberStampCardEntity>[];
    for (final productId in ids) {
      final service = serviceById[productId];
      final card = byId[productId];
      final goal = _normalizeGoal(service?.goal);
      final balance = card?.balance ?? 0;
      final rewardName = (service?.rewardProductName.trim().isNotEmpty ?? false)
          ? service!.rewardProductName.trim()
          : (service?.name ?? card?.name ?? productId);
      final rewardQty = (service?.rewardQuantity ?? 1).clamp(1, 20);
      final rewardLabel = rewardQty > 1 ? '$rewardName $rewardQty' : rewardName;
      result.add(
        MemberStampCardEntity(
          productId: productId,
          name: card?.name ?? service?.name ?? productId,
          balance: balance,
          goal: goal,
          stamps: balance < 0 ? 0 : balance % goal,
          rewards: balance < 0 ? 0 : balance ~/ goal,
          rewardLabel: rewardLabel,
          color: service?.color ?? 'purple',
        ),
      );
    }
    result.sort((a, b) => a.name.compareTo(b.name));
    return result;
  }

  int _normalizeGoal(int? goal) {
    if (goal == null || goal < 2 || goal > 50) return 10;
    return goal;
  }

  DateTime? _readDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
