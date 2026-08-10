import 'package:drift/drift.dart';

import '../database/app_database.dart';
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
    StockMovements,
    SyncOutbox,
  ],
)
class SaleDao extends DatabaseAccessor<AppDatabase> with _$SaleDaoMixin {
  SaleDao(super.db);

  Future<List<Sale>> getRecent({int limit = 50}) => (select(sales)
        ..orderBy([(row) => OrderingTerm.desc(row.createdAt)])
        ..limit(limit))
      .get();

  Future<Sale?> findById(String id) =>
      (select(sales)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<SaleItem>> getItemsForSale(String saleId) =>
      (select(saleItems)..where((row) => row.saleId.equals(saleId))).get();

  Future<void> completeSale({
    required SalesCompanion sale,
    required List<SaleItemsCompanion> items,
    required List<StockMovementsCompanion> stockMovementEntries,
    SyncOutboxCompanion? outboxEntry,
  }) {
    return transaction(() async {
      await into(sales).insert(sale);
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

        final product = await (select(products)
              ..where((row) => row.id.equals(productId)))
            .getSingleOrNull();
        if (product == null) {
          continue;
        }

        await (update(products)..where((row) => row.id.equals(productId)))
            .write(
          ProductsCompanion(
            stock: Value(product.stock + delta),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          ),
        );
      }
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
              id: '${saleId}-void-${item.id}',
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
        SalesCompanion(
          status: const Value('voided'),
          syncStatus: const Value('pending'),
        ),
      );

      await batch((batch) {
        batch.insertAll(stockMovements, stockReversals);
        batch.insert(syncOutbox, outboxEntry);
      });

      for (final entry in stockReversals) {
        await adjustProductStock(entry.productId.value, entry.quantityDelta.value);
      }
    });
  }

  Future<DailySalesSummaryData> getDailySummary(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));

    final rows = await (select(sales)
          ..where(
            (row) =>
                row.status.equals('completed') &
                row.createdAt.isBiggerOrEqualValue(start) &
                row.createdAt.isSmallerThanValue(end),
          ))
        .get();

    final totalAmount =
        rows.fold<double>(0, (sum, row) => sum + row.totalAmount);
    return DailySalesSummaryData(
      totalAmount: totalAmount,
      transactionCount: rows.length,
    );
  }

  Future<List<TopProductSalesData>> getTopProducts({
    required DateTime from,
    required DateTime to,
    int limit = 10,
  }) async {
    final query = select(saleItems).join([
      innerJoin(sales, sales.id.equalsExp(saleItems.saleId)),
    ])
      ..where(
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
    final product = await (select(products)
          ..where((row) => row.id.equals(productId)))
        .getSingleOrNull();
    if (product == null) {
      return;
    }

    await (update(products)..where((row) => row.id.equals(productId))).write(
      ProductsCompanion(
        stock: Value(product.stock + delta),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<void> recordStockMovement({
    required StockMovementsCompanion movement,
    SyncOutboxCompanion? outboxEntry,
  }) {
    return transaction(() async {
      await into(stockMovements).insert(movement);
      if (outboxEntry != null) {
        await into(syncOutbox).insert(outboxEntry);
      }
      await adjustProductStock(
        movement.productId.value,
        movement.quantityDelta.value,
      );
    });
  }
}

class DailySalesSummaryData {
  const DailySalesSummaryData({
    required this.totalAmount,
    required this.transactionCount,
  });

  final double totalAmount;
  final int transactionCount;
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
