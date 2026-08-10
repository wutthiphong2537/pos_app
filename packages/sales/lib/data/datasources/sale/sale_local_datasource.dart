import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:common/common.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/cart_item_entity.dart';
import '../../../domain/entities/sale_summary_entity.dart';

abstract interface class SaleLocalDataSource {
  Future<CompletedSaleEntity> completeSale({
    required List<CartItemEntity> items,
    required double cashReceived,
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
  );

  final db.SaleDao _saleDao;
  final db.ProductDao _productDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final Uuid _uuid = const Uuid();

  @override
  Future<CompletedSaleEntity> completeSale({
    required List<CartItemEntity> items,
    required double cashReceived,
  }) async {
    if (items.isEmpty) {
      throw const UnknownException(message: 'ตะกร้าว่าง ไม่สามารถชำระเงินได้');
    }

    final totalAmount = items.fold<double>(0, (sum, item) => sum + item.subtotal);
    if (cashReceived < totalAmount) {
      throw const UnknownException(message: 'เงินที่รับน้อยกว่ายอดชำระ');
    }

    for (final item in items) {
      final product = await _productDao.findById(item.productId);
      if (product == null) {
        throw UnknownException(message: 'ไม่พบสินค้า: ${item.productName}');
      }
    }

    final saleId = _uuid.v4();
    final now = DateTime.now();
    final changeAmount = cashReceived - totalAmount;

    final sale = db.SalesCompanion.insert(
      id: saleId,
      totalAmount: totalAmount,
      cashReceived: Value(cashReceived),
      changeAmount: Value(changeAmount),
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

    final stockMovements = items
        .map(
          (item) => db.StockMovementsCompanion.insert(
            id: _uuid.v4(),
            productId: item.productId,
            quantityDelta: -item.quantity,
            referenceType: 'sale',
            referenceId: saleId,
            createdAt: now,
          ),
        )
        .toList();

    final outboxEntry = db.SyncOutboxCompanion.insert(
      id: _uuid.v4(),
      entityType: 'sale',
      entityId: saleId,
      payload: jsonEncode({
        'saleId': saleId,
        'totalAmount': totalAmount,
        'cashReceived': cashReceived,
        'changeAmount': changeAmount,
        'itemCount': items.length,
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

    return CompletedSaleEntity(
      saleId: saleId,
      totalAmount: totalAmount,
      cashReceived: cashReceived,
      changeAmount: changeAmount,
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
        entityType: 'product',
        entityId: productId,
        payload: jsonEncode({'productId': productId}),
      );
    }
  }
}
