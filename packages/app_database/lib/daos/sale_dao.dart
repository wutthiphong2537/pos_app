import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/product_batches.dart';
import '../tables/product_stock_by_location.dart';
import '../tables/products.dart';
import '../tables/sale_items.dart';
import '../tables/sales.dart';
import '../tables/stock_movements.dart';
import '../tables/sync_outbox.dart';

part 'sale_dao.g.dart';

@DriftAccessor(
  tables: [
    Sales,
    SaleItems,
    Products,
    ProductBatches,
    ProductStockByLocation,
    StockMovements,
    SyncOutbox,
  ],
)
class SaleDao extends DatabaseAccessor<AppDatabase> with _$SaleDaoMixin {
  SaleDao(super.db);

  Future<List<Sale>> getRecent({int limit = 50}) =>
      (select(sales)
            ..orderBy([(row) => OrderingTerm.desc(row.createdAt)])
            ..limit(limit))
          .get();

  Future<Sale?> findById(String id) =>
      (select(sales)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<Sale>> listByCustomerId(String customerId) =>
      (select(sales)
            ..where((row) => row.customerId.equals(customerId))
            ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
          .get();

  Future<void> attachReceiptCouponCode({
    required String saleId,
    required String code,
  }) => (update(sales)..where((row) => row.id.equals(saleId))).write(
    SalesCompanion(
      receiptCouponCode: Value(code),
      syncStatus: const Value('pending'),
    ),
  );

  Future<List<SaleItem>> getItemsForSale(String saleId) =>
      (select(saleItems)..where((row) => row.saleId.equals(saleId))).get();

  Future<List<StockMovement>> getSaleStockMovements(String saleId) =>
      (select(stockMovements)..where(
            (row) =>
                row.referenceType.equals('sale') &
                row.referenceId.equals(saleId),
          ))
          .get();

  Future<int> nextReceiptSeq() async {
    final maxExp = sales.receiptSeq.max();
    final row = await (selectOnly(sales)..addColumns([maxExp])).getSingle();
    return (row.read(maxExp) ?? 0) + 1;
  }

  /// Returns the assigned receipt number when [receiptPrefix] is given.
  Future<String?> completeSale({
    required SalesCompanion sale,
    required List<SaleItemsCompanion> items,
    required List<StockMovementsCompanion> stockMovementEntries,
    SyncOutboxCompanion? outboxEntry,
    String? receiptPrefix,
  }) {
    return transaction(() async {
      String? receiptNo;
      var saleRow = sale;
      if (receiptPrefix != null) {
        final seq = await nextReceiptSeq();
        receiptNo = '$receiptPrefix-${seq.toString().padLeft(6, '0')}';
        saleRow = sale.copyWith(
          receiptSeq: Value(seq),
          receiptNo: Value(receiptNo),
        );
      }
      await into(sales).insert(saleRow);
      await batch((batch) {
        batch
          ..insertAll(saleItems, items)
          ..insertAll(stockMovements, stockMovementEntries);
        if (outboxEntry != null) {
          batch.insert(syncOutbox, outboxEntry);
        }
      });

      for (final entry in stockMovementEntries) {
        final productId = entry.productId.value;
        final delta = entry.quantityDelta.value;
        final hasLocation =
            entry.locationId.present && entry.locationId.value != null;
        final hasBatch = entry.batchId.present && entry.batchId.value != null;
        if (hasLocation || hasBatch) {
          continue;
        }

        final product = await (select(
          products,
        )..where((row) => row.id.equals(productId))).getSingleOrNull();
        if (product == null) {
          continue;
        }

        await (update(
          products,
        )..where((row) => row.id.equals(productId))).write(
          ProductsCompanion(
            stock: Value(product.stock + delta),
            syncStatus: const Value('pending'),
          ),
        );
      }
      return receiptNo;
    });
  }

  Future<void> voidSale({
    required String saleId,
    required SyncOutboxCompanion outboxEntry,
  }) {
    return transaction(() async {
      final sale = await findById(saleId);
      if (sale == null || sale.status != 'completed') {
        return;
      }

      final items = await getItemsForSale(saleId);
      final now = DateTime.now();
      final stockReversals = items
          .map(
            (item) => StockMovementsCompanion.insert(
              id: '$saleId-void-${item.id}',
              productId: item.productId ?? '',
              quantityDelta: item.quantity,
              referenceType: 'void',
              referenceId: saleId,
              createdAt: now,
            ),
          )
          .where((entry) => entry.productId.value.isNotEmpty)
          .toList();

      await (update(sales)..where((row) => row.id.equals(saleId))).write(
        const SalesCompanion(
          status: Value('voided'),
          syncStatus: Value('pending'),
        ),
      );

      await batch((batch) {
        batch
          ..insertAll(stockMovements, stockReversals)
          ..insert(syncOutbox, outboxEntry);
      });

      final originalMovements =
          await (select(stockMovements)..where(
                (row) =>
                    row.referenceType.equals('sale') &
                    row.referenceId.equals(saleId),
              ))
              .get();

      final restoredProductIds = <String>{};
      final locationRestoredProductIds = <String>{};
      for (final movement in originalMovements) {
        final locationId = movement.locationId;
        if (locationId != null && movement.quantityDelta < 0) {
          final restoreQty = -movement.quantityDelta;
          final stockRow =
              await (select(productStockByLocation)..where(
                    (row) =>
                        row.productId.equals(movement.productId) &
                        row.locationId.equals(locationId),
                  ))
                  .getSingleOrNull();

          if (stockRow != null) {
            await (update(
              productStockByLocation,
            )..where((row) => row.id.equals(stockRow.id))).write(
              ProductStockByLocationCompanion(
                quantity: Value(stockRow.quantity + restoreQty),
                updatedAt: Value(now),
                syncStatus: const Value('pending'),
              ),
            );
          } else {
            await into(productStockByLocation).insert(
              ProductStockByLocationCompanion.insert(
                id: '$saleId-loc-${movement.id}',
                productId: movement.productId,
                locationId: locationId,
                quantity: Value(restoreQty),
                updatedAt: now,
                syncStatus: const Value('pending'),
              ),
            );
          }
          locationRestoredProductIds.add(movement.productId);
          continue;
        }

        final batchId = movement.batchId;
        if (batchId == null || movement.quantityDelta >= 0) {
          continue;
        }

        final batch = await (select(
          productBatches,
        )..where((row) => row.id.equals(batchId))).getSingleOrNull();
        if (batch == null) {
          continue;
        }

        await (update(
          productBatches,
        )..where((row) => row.id.equals(batchId))).write(
          ProductBatchesCompanion(
            quantity: Value(batch.quantity + (-movement.quantityDelta)),
            updatedAt: Value(now),
            syncStatus: const Value('pending'),
          ),
        );
        restoredProductIds.add(batch.productId);
      }

      for (final productId in restoredProductIds) {
        final product = await (select(
          products,
        )..where((row) => row.id.equals(productId))).getSingleOrNull();
        if (product == null || !product.tracksExpiry) {
          continue;
        }

        final total = await _sumBatchQuantity(productId);
        await (update(
          products,
        )..where((row) => row.id.equals(productId))).write(
          ProductsCompanion(
            stock: Value(total),
            syncStatus: const Value('pending'),
          ),
        );
      }

      for (final productId in locationRestoredProductIds) {
        final product = await (select(
          products,
        )..where((row) => row.id.equals(productId))).getSingleOrNull();
        if (product == null || product.tracksExpiry) {
          continue;
        }

        final total = await _sumLocationQuantity(productId);
        await (update(
          products,
        )..where((row) => row.id.equals(productId))).write(
          ProductsCompanion(
            stock: Value(total),
            syncStatus: const Value('pending'),
          ),
        );
      }

      for (final entry in stockReversals) {
        final productId = entry.productId.value;
        if (locationRestoredProductIds.contains(productId)) {
          continue;
        }
        final product = await (select(
          products,
        )..where((row) => row.id.equals(productId))).getSingleOrNull();
        if (product == null || product.tracksExpiry) {
          continue;
        }
        await adjustProductStock(productId, entry.quantityDelta.value);
      }
    });
  }

  Future<int> _sumLocationQuantity(String productId) async {
    final sumExp = productStockByLocation.quantity.sum();
    final query = selectOnly(productStockByLocation)
      ..addColumns([sumExp])
      ..where(productStockByLocation.productId.equals(productId));
    final row = await query.getSingle();
    return row.read(sumExp) ?? 0;
  }

  Future<int> _sumBatchQuantity(String productId) async {
    final sumExp = productBatches.quantity.sum();
    final query = selectOnly(productBatches)
      ..addColumns([sumExp])
      ..where(productBatches.productId.equals(productId));
    final row = await query.getSingle();
    return row.read(sumExp) ?? 0;
  }

  Future<DailySalesSummaryData> getDailySummary(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));

    final rows =
        await (select(sales)..where(
              (row) =>
                  row.status.equals('completed') &
                  row.createdAt.isBiggerOrEqualValue(start) &
                  row.createdAt.isSmallerThanValue(end),
            ))
            .get();

    final totalAmount = rows.fold<double>(
      0,
      (sum, row) => sum + row.totalAmount,
    );
    final amountByMethod = <String, double>{};
    final countByMethod = <String, int>{};
    var vatableAmount = 0.0;
    var vatAmount = 0.0;
    var exemptAmount = 0.0;
    for (final row in rows) {
      final method = row.paymentMethod;
      amountByMethod[method] = (amountByMethod[method] ?? 0) + row.totalAmount;
      countByMethod[method] = (countByMethod[method] ?? 0) + 1;
      vatableAmount += row.vatableAmount;
      vatAmount += row.vatAmount;
      exemptAmount += row.exemptAmount;
    }
    return DailySalesSummaryData(
      totalAmount: totalAmount,
      transactionCount: rows.length,
      amountByPaymentMethod: amountByMethod,
      countByPaymentMethod: countByMethod,
      vatableAmount: vatableAmount,
      vatAmount: vatAmount,
      exemptAmount: exemptAmount,
    );
  }

  Future<List<TopProductSalesData>> getTopProducts({
    required DateTime from,
    required DateTime to,
    int limit = 10,
  }) async {
    final query =
        select(
          saleItems,
        ).join([innerJoin(sales, sales.id.equalsExp(saleItems.saleId))])..where(
          sales.status.equals('completed') &
              sales.createdAt.isBiggerOrEqualValue(from) &
              sales.createdAt.isSmallerThanValue(to),
        );

    final rows = await query.get();
    final totals = <String, TopProductSalesData>{};

    for (final row in rows) {
      final item = row.readTable(saleItems);
      final key = item.productId ?? item.productName;
      final existing = totals[key];
      if (existing == null) {
        totals[key] = TopProductSalesData(
          productId: item.productId,
          productName: item.productName,
          quantitySold: item.quantity,
          revenue: item.subtotal,
        );
      } else {
        totals[key] = TopProductSalesData(
          productId: existing.productId,
          productName: existing.productName,
          quantitySold: existing.quantitySold + item.quantity,
          revenue: existing.revenue + item.subtotal,
        );
      }
    }

    final sorted = totals.values.toList()
      ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));
    if (sorted.length <= limit) {
      return sorted;
    }
    return sorted.sublist(0, limit);
  }

  Future<void> adjustProductStock(String productId, int delta) async {
    final product = await (select(
      products,
    )..where((row) => row.id.equals(productId))).getSingleOrNull();
    if (product == null) {
      return;
    }

    await (update(products)..where((row) => row.id.equals(productId))).write(
      ProductsCompanion(
        stock: Value(product.stock + delta),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<void> recordStockMovement({
    required StockMovementsCompanion movement,
    SyncOutboxCompanion? outboxEntry,
    bool adjustStock = true,
  }) {
    return transaction(() async {
      await into(stockMovements).insert(movement);
      if (outboxEntry != null) {
        await into(syncOutbox).insert(outboxEntry);
      }
      if (adjustStock) {
        await adjustProductStock(
          movement.productId.value,
          movement.quantityDelta.value,
        );
      }
    });
  }

  Future<void> insertStockMovement(StockMovementsCompanion movement) {
    return into(stockMovements).insert(movement);
  }
}

class DailySalesSummaryData {
  const DailySalesSummaryData({
    required this.totalAmount,
    required this.transactionCount,
    this.amountByPaymentMethod = const {},
    this.countByPaymentMethod = const {},
    this.vatableAmount = 0,
    this.vatAmount = 0,
    this.exemptAmount = 0,
  });

  final double totalAmount;
  final int transactionCount;
  final Map<String, double> amountByPaymentMethod;
  final Map<String, int> countByPaymentMethod;
  final double vatableAmount;
  final double vatAmount;
  final double exemptAmount;
}

class TopProductSalesData {
  const TopProductSalesData({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.revenue,
  });

  final String? productId;
  final String productName;
  final int quantitySold;
  final double revenue;
}
