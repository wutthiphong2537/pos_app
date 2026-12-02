import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:common/common.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/cart_customer_entity.dart';
import '../../../domain/entities/cart_item_entity.dart';
import '../../../domain/entities/payment_method.dart';
import '../../../domain/entities/sale_summary_entity.dart';
import '../../../domain/loyalty/loyalty_points.dart';

abstract interface class SaleLocalDataSource {
  Future<CompletedSaleEntity> completeSale({
    required List<CartItemEntity> items,
    required double amountReceived,
    required PaymentMethod paymentMethod,
    CartCustomerEntity? customer,
    int pointsToRedeem = 0,
  });

  Future<List<SaleSummaryEntity>> getRecentSales({int limit = 50});

  Future<void> voidSale(String saleId);
}

@LazySingleton(as: SaleLocalDataSource)
class SaleLocalDataSourceImpl implements SaleLocalDataSource {
  SaleLocalDataSourceImpl(
    this._saleDao,
    this._productDao,
    this._syncOutboxDao,
    this._batchDao,
    this._stockByLocationDao,
    this._customerDao,
  );

  final db.SaleDao _saleDao;
  final db.ProductDao _productDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final db.ProductBatchDao _batchDao;
  final db.ProductStockByLocationDao _stockByLocationDao;
  final db.CustomerDao _customerDao;
  final Uuid _uuid = const Uuid();

  @override
  Future<CompletedSaleEntity> completeSale({
    required List<CartItemEntity> items,
    required double amountReceived,
    required PaymentMethod paymentMethod,
    CartCustomerEntity? customer,
    int pointsToRedeem = 0,
  }) async {
    if (items.isEmpty) {
      throw const UnknownException(message: 'ตะกร้าว่าง ไม่สามารถชำระเงินได้');
    }

    final subtotal = items.fold<double>(
      0,
      (sum, item) => sum + item.subtotal,
    );

    final settingsRow = await _customerDao.getLoyaltySettings();
    final rules = settingsRow == null
        ? LoyaltyRules.defaults
        : LoyaltyRules(
            earnEnabled: settingsRow.earnEnabled,
            earnBahtPerPoint: settingsRow.earnBahtPerPoint,
            redeemEnabled: settingsRow.redeemEnabled,
            redeemBahtPerPoint: settingsRow.redeemBahtPerPoint,
          );

    var pointsRedeemed = 0;
    var pointsDiscount = 0.0;
    var pointsEarned = 0;
    CartCustomerEntity? attached = customer;

    if (attached != null) {
      final fresh = await _customerDao.findById(attached.id);
      final balance = fresh?.pointsBalance ?? attached.pointsBalance;
      final redeem = calculateRedeemDiscount(
        pointsRedeemed: pointsToRedeem,
        pointsBalance: balance,
        subtotalBaht: subtotal,
        rules: rules,
      );
      pointsRedeemed = redeem.points;
      pointsDiscount = redeem.discountBaht;
      final payable = subtotal - pointsDiscount;
      pointsEarned = calculateEarnedPoints(
        netBahtAfterDiscount: payable,
        rules: rules,
      );
      attached = CartCustomerEntity(
        id: attached.id,
        code: fresh?.code ?? attached.code,
        name: fresh?.name ?? attached.name,
        phone: fresh?.phone ?? attached.phone,
        pointsBalance: balance,
      );
    }

    final totalAmount = subtotal - pointsDiscount;
    if (amountReceived < totalAmount) {
      throw const UnknownException(message: 'ยอดที่รับน้อยกว่ายอดชำระ');
    }

    for (final item in items) {
      final product = await _productDao.findById(item.productId);
      if (product == null) {
        throw UnknownException(message: 'ไม่พบสินค้า: ${item.productName}');
      }
    }

    final saleId = _uuid.v4();
    final now = DateTime.now();
    final changeAmount = paymentMethod.recordsChange
        ? amountReceived - totalAmount
        : 0.0;

    final sale = db.SalesCompanion.insert(
      id: saleId,
      totalAmount: totalAmount,
      cashReceived: Value(amountReceived),
      changeAmount: Value(changeAmount),
      paymentMethod: Value(paymentMethod.name),
      customerId: Value(attached?.id),
      customerCode: Value(attached?.code),
      customerName: Value(attached?.name),
      pointsRedeemed: Value(pointsRedeemed),
      pointsEarned: Value(pointsEarned),
      pointsDiscount: Value(pointsDiscount),
      earnBahtPerPoint: Value(rules.earnBahtPerPoint),
      redeemBahtPerPoint: Value(rules.redeemBahtPerPoint),
      createdAt: now,
    );

    final saleItems = items
        .map(
          (item) => db.SaleItemsCompanion.insert(
            id: _uuid.v4(),
            saleId: saleId,
            productId: Value(item.productId),
            productName: item.productName,
            barcode: Value(item.barcode),
            unitPrice: item.unitPrice,
            quantity: item.quantity,
            subtotal: item.subtotal,
          ),
        )
        .toList();

    final stockMovements = <db.StockMovementsCompanion>[];
    for (final item in items) {
      final product = await _productDao.findById(item.productId);
      if (product == null) {
        continue;
      }

      if (product.tracksExpiry) {
        final batchMovements = await _batchDao.deductFifoMovements(
          productId: item.productId,
          quantity: item.quantity,
          referenceType: 'sale',
          referenceId: saleId,
          createdAt: now,
          allowNegative: true,
        );
        stockMovements.addAll(batchMovements);
      } else {
        final locationMovements = await _stockByLocationDao.deductFromLocations(
          productId: item.productId,
          quantity: item.quantity,
          primaryLocationId: product.primaryLocationId,
          referenceType: 'sale',
          referenceId: saleId,
          createdAt: now,
          allowNegative: true,
        );
        stockMovements.addAll(locationMovements);
      }
    }

    final outboxEntry = db.SyncOutboxCompanion.insert(
      id: _uuid.v4(),
      entityType: 'sale',
      entityId: saleId,
      payload: jsonEncode({
        'saleId': saleId,
        'totalAmount': totalAmount,
        'cashReceived': amountReceived,
        'changeAmount': changeAmount,
        'paymentMethod': paymentMethod.name,
        'itemCount': items.length,
        'customerId': attached?.id,
        'createdAt': now.toIso8601String(),
      }),
      createdAt: now,
    );

    await _saleDao.completeSale(
      sale: sale,
      items: saleItems,
      stockMovementEntries: stockMovements,
      outboxEntry: outboxEntry,
    );

    if (attached != null) {
      final delta = pointsEarned - pointsRedeemed;
      final nextBalance =
          (attached.pointsBalance + delta).clamp(0, 1 << 30);
      await _customerDao.updatePointsBalance(attached.id, nextBalance);
      if (delta != 0) {
        await _syncOutboxDao.enqueueUpsert(
          id: _uuid.v4(),
          entityType: 'customer_points',
          entityId: attached.id,
          payload: jsonEncode({
            'customerId': attached.id,
            'delta': delta,
            'saleId': saleId,
          }),
        );
      }
    }

    for (final item in items) {
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'product_stock',
        entityId: item.productId,
        payload: jsonEncode({'productId': item.productId}),
      );
    }

    for (final movement in stockMovements) {
      final batchId = movement.batchId.value;
      if (batchId != null) {
        await _syncOutboxDao.enqueueUpsert(
          id: _uuid.v4(),
          entityType: 'product_batch',
          entityId: batchId,
          payload: jsonEncode({'batchId': batchId}),
        );
        continue;
      }

      final locationId = movement.locationId.value;
      if (locationId == null) {
        continue;
      }
      final stockRow = await _stockByLocationDao.findByProductAndLocation(
        productId: movement.productId.value,
        locationId: locationId,
      );
      if (stockRow == null) {
        continue;
      }
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'product_stock_by_location',
        entityId: stockRow.id,
        payload: jsonEncode({'rowId': stockRow.id}),
      );
    }

    return CompletedSaleEntity(
      saleId: saleId,
      totalAmount: totalAmount,
      cashReceived: amountReceived,
      changeAmount: changeAmount,
      paymentMethod: paymentMethod,
      createdAt: now,
      items: items
          .map(
            (item) => SaleReceiptItemEntity(
              productName: item.productName,
              unitPrice: item.unitPrice,
              quantity: item.quantity,
              subtotal: item.subtotal,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<List<SaleSummaryEntity>> getRecentSales({int limit = 50}) async {
    final sales = await _saleDao.getRecent(limit: limit);
    final summaries = <SaleSummaryEntity>[];

    for (final sale in sales) {
      final items = await _saleDao.getItemsForSale(sale.id);
      summaries.add(
        SaleSummaryEntity(
          id: sale.id,
          totalAmount: sale.totalAmount,
          status: sale.status,
          createdAt: sale.createdAt,
          itemCount: items.length,
          paymentMethod: PaymentMethod.fromStorage(sale.paymentMethod),
        ),
      );
    }

    return summaries;
  }

  @override
  Future<void> voidSale(String saleId) async {
    final sale = await _saleDao.findById(saleId);
    if (sale == null) {
      throw const UnknownException(message: 'ไม่พบบิล');
    }
    if (sale.status != 'completed') {
      throw const UnknownException(message: 'บิลนี้ถูกยกเลิกแล้ว');
    }

    final items = await _saleDao.getItemsForSale(saleId);
    final now = DateTime.now();
    final outboxEntry = db.SyncOutboxCompanion.insert(
      id: _uuid.v4(),
      entityType: 'sale_void',
      entityId: saleId,
      payload: jsonEncode({
        'saleId': saleId,
        'voidedAt': now.toIso8601String(),
      }),
      createdAt: now,
    );

    await _saleDao.voidSale(saleId: saleId, outboxEntry: outboxEntry);

    for (final item in items) {
      final productId = item.productId;
      if (productId == null || productId.isEmpty) {
        continue;
      }
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'product_stock',
        entityId: productId,
        payload: jsonEncode({'productId': productId}),
      );
    }
  }
}
