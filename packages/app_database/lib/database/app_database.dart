import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../daos/category_dao.dart';
import '../daos/coupon_dao.dart';
import '../daos/customer_dao.dart';
import '../daos/laundry_dao.dart';
import '../daos/location_count_dao.dart';
import '../daos/manual_discount_settings_dao.dart';
import '../daos/money_service_dao.dart';
import '../daos/product_batch_dao.dart';
import '../daos/product_dao.dart';
import '../daos/product_location_assignment_dao.dart';
import '../daos/product_stock_by_location_dao.dart';
import '../daos/promotion_dao.dart';
import '../daos/sale_dao.dart';
import '../daos/staff_dao.dart';
import '../daos/storage_location_dao.dart';
import '../daos/sync_entity_dao.dart';
import '../daos/sync_log_dao.dart';
import '../daos/sync_outbox_dao.dart';
import '../models/money_service_settings_seed.dart';
import '../tables/categories.dart';
import '../tables/coupon_campaigns.dart';
import '../tables/coupon_redemptions.dart';
import '../tables/coupons.dart';
import '../tables/customers.dart';
import '../tables/laundry_cards.dart';
import '../tables/laundry_services.dart';
import '../tables/loyalty_settings.dart';
import '../tables/manual_discount_settings.dart';
import '../tables/money_service_orders.dart';
import '../tables/money_service_settings.dart';
import '../tables/product_batches.dart';
import '../tables/product_location_assignments.dart';
import '../tables/product_stock_by_location.dart';
import '../tables/products.dart';
import '../tables/promotions.dart';
import '../tables/receipt_coupon_settings.dart';
import '../tables/sale_items.dart';
import '../tables/sales.dart';
import '../tables/staff.dart';
import '../tables/stock_movements.dart';
import '../tables/storage_locations.dart';
import '../tables/sync_history_items.dart';
import '../tables/sync_logs.dart';
import '../tables/sync_outbox.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    StorageLocations,
    Products,
    ProductBatches,
    ProductStockByLocation,
    ProductLocationAssignments,
    Sales,
    SaleItems,
    StockMovements,
    SyncOutbox,
    SyncLogs,
    SyncHistoryItems,
    Staff,
    Customers,
    LoyaltySettings,
    ManualDiscountSettings,
    MoneyServiceSettings,
    MoneyServiceOrders,
    Promotions,
    CouponCampaigns,
    Coupons,
    CouponRedemptions,
    ReceiptCouponSettings,
    LaundryServices,
    LaundryCards,
  ],
  daos: [
    CategoryDao,
    StorageLocationDao,
    LocationCountDao,
    ProductDao,
    ProductBatchDao,
    ProductStockByLocationDao,
    ProductLocationAssignmentDao,
    SaleDao,
    StaffDao,
    CustomerDao,
    ManualDiscountSettingsDao,
    MoneyServiceDao,
    PromotionDao,
    CouponDao,
    LaundryDao,
    SyncOutboxDao,
    SyncLogDao,
    SyncEntityDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 26;

  @override
  Migrator createMigrator() => _IdempotentMigrator(this);

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    // Builds up to 1.0.0+25 migrated without a transaction, so a failed
    // upgrade can leave columns and seed rows behind while the stored schema
    // version stays old. Every step must be safe to re-run.
    onUpgrade: (Migrator m, int from, int to) => transaction(() async {
      if (from < 2) {
        await m.addColumn(products, products.isQuickKey);
        await m.addColumn(products, products.imageLocalPath);
        await m.addColumn(products, products.imageStoragePath);
        await m.addColumn(products, products.imageUrl);
        await m.addColumn(products, products.imageUpdatedAt);
      }
      if (from < 3) {
        await m.createTable(staff);
      }
      if (from < 4) {
        await m.addColumn(products, products.tracksExpiry);
        await m.addColumn(products, products.expiryAlertDays);
        await m.addColumn(products, products.defaultShelfLifeDays);
        await m.createTable(productBatches);
        await m.addColumn(stockMovements, stockMovements.batchId);
        await m.addColumn(stockMovements, stockMovements.note);
      }
      if (from < 5) {
        await m.createTable(storageLocations);
        await m.createTable(productStockByLocation);
        await m.addColumn(products, products.primaryLocationId);
        await m.addColumn(productBatches, productBatches.locationId);
        await m.addColumn(stockMovements, stockMovements.locationId);
        await _migrateStorageLocationsV5();
      }
      if (from < 6) {
        await m.createTable(productLocationAssignments);
        await _migrateProductLocationAssignmentsV6();
      }
      if (from < 7) {
        await _migrateProductStockByLocationV7();
      }
      if (from < 8) {
        await _migrateProductBatchStockV8();
      }
      if (from < 9) {
        await m.addColumn(categories, categories.sortOrder);
        await _migrateCategorySortOrderV9();
      }
      if (from < 10) {
        await m.addColumn(sales, sales.paymentMethod);
      }
      if (from < 11) {
        await m.addColumn(products, products.isVatable);
        await m.addColumn(saleItems, saleItems.isVatable);
        await m.addColumn(sales, sales.vatRate);
        await m.addColumn(sales, sales.vatableAmount);
        await m.addColumn(sales, sales.vatAmount);
        await m.addColumn(sales, sales.exemptAmount);
        await m.addColumn(sales, sales.receiptNo);
        await m.addColumn(sales, sales.receiptSeq);
      }
      if (from < 12) {
        await m.createTable(syncLogs);
      }
      if (from < 13) {
        await m.createTable(customers);
        await m.createTable(loyaltySettings);
        await m.addColumn(sales, sales.customerId);
        await m.addColumn(sales, sales.customerCode);
        await m.addColumn(sales, sales.customerName);
        await m.addColumn(sales, sales.pointsRedeemed);
        await m.addColumn(sales, sales.pointsEarned);
        await m.addColumn(sales, sales.pointsDiscount);
        await m.addColumn(sales, sales.earnBahtPerPoint);
        await m.addColumn(sales, sales.redeemBahtPerPoint);
        await into(loyaltySettings).insert(
          LoyaltySettingsCompanion.insert(id: CustomerDao.loyaltySettingsRowId),
          mode: InsertMode.insertOrIgnore,
        );
      }
      if (from < 14) {
        await m.createTable(moneyServiceSettings);
        await m.createTable(moneyServiceOrders);
        await into(moneyServiceSettings).insert(
          MoneyServiceSettingsCompanion.insert(
            id: MoneyServiceDao.settingsRowId,
            payloadJson: MoneyServiceSettingsSeed.payloadJson.trim(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
      if (from < 15) {
        await m.addColumn(moneyServiceOrders, moneyServiceOrders.bankName);
        await m.addColumn(
          moneyServiceOrders,
          moneyServiceOrders.bankAccountNumber,
        );
      }
      if (from < 16) {
        await m.addColumn(
          moneyServiceOrders,
          moneyServiceOrders.feeDiscountSatang,
        );
      }
      if (from < 17) {
        await m.addColumn(customers, customers.customerGroup);
        await m.createTable(promotions);
        await m.addColumn(sales, sales.customerGroup);
        await m.addColumn(sales, sales.promoDiscount);
        await m.addColumn(sales, sales.appliedPromotionsJson);
        await m.addColumn(sales, sales.subtotalAmount);
      }
      if (from < 18) {
        await m.createTable(manualDiscountSettings);
        await m.addColumn(sales, sales.lineManualDiscount);
        await m.addColumn(sales, sales.billManualDiscount);
        await m.addColumn(sales, sales.manualDiscount);
        await m.addColumn(sales, sales.billManualDiscountReason);
        await m.addColumn(sales, sales.manualDiscountApprovedByUid);
        await m.addColumn(sales, sales.manualDiscountApprovedByName);
        await m.addColumn(saleItems, saleItems.manualDiscount);
        await m.addColumn(saleItems, saleItems.manualDiscountReason);
        await m.addColumn(saleItems, saleItems.manualDiscountKind);
        await m.addColumn(saleItems, saleItems.manualDiscountValue);
        await into(manualDiscountSettings).insert(
          ManualDiscountSettingsCompanion.insert(
            id: ManualDiscountSettingsDao.settingsRowId,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
      if (from < 19) {
        await m.createTable(couponCampaigns);
        await m.createTable(coupons);
        await m.createTable(couponRedemptions);
        await m.addColumn(sales, sales.couponCode);
        await m.addColumn(sales, sales.couponCampaignId);
        await m.addColumn(sales, sales.couponName);
        await m.addColumn(sales, sales.couponDiscount);
      }
      if (from < 20) {
        await m.createTable(syncHistoryItems);
      }
      if (from < 21) {
        await m.createTable(receiptCouponSettings);
      }
      if (from < 22) {
        await m.addColumn(sales, sales.receiptCouponCode);
      }
      if (from < 23) {
        await m.createTable(laundryServices);
        await m.createTable(laundryCards);
        await m.addColumn(sales, sales.laundryJson);
      }
      if (from < 24) {
        await m.addColumn(laundryServices, laundryServices.goal);
        await m.addColumn(laundryServices, laundryServices.rewardProductId);
        await m.addColumn(laundryServices, laundryServices.rewardProductName);
        await m.addColumn(laundryServices, laundryServices.rewardQuantity);
      }
      if (from < 25) {
        await m.addColumn(products, products.earnsPoints);
      }
      if (from < 26) {
        await m.addColumn(laundryServices, laundryServices.color);
      }
    }),
  );

  Future<void> _migrateStorageLocationsV5() async {
    const uuid = Uuid();
    final now = DateTime.now();
    final defaultId = uuid.v4();

    await into(storageLocations).insert(
      StorageLocationsCompanion.insert(
        id: defaultId,
        code: StorageLocationDao.defaultLocationCode,
        name: 'คลังหลัก',
        sortOrder: const Value(0),
        isActive: const Value(true),
        createdAt: now,
        updatedAt: now,
        syncStatus: const Value('synced'),
      ),
    );

    final allProducts = await select(products).get();
    for (final product in allProducts) {
      if (product.tracksExpiry) {
        await (update(
          productBatches,
        )..where((row) => row.productId.equals(product.id))).write(
          ProductBatchesCompanion(
            locationId: Value(defaultId),
            updatedAt: Value(now),
          ),
        );
        continue;
      }

      if (product.stock <= 0) {
        continue;
      }

      await into(productStockByLocation).insert(
        ProductStockByLocationCompanion.insert(
          id: uuid.v4(),
          productId: product.id,
          locationId: defaultId,
          quantity: Value(product.stock),
          updatedAt: now,
          syncStatus: const Value('synced'),
        ),
      );

      await (update(products)..where((row) => row.id.equals(product.id))).write(
        ProductsCompanion(
          primaryLocationId: Value(defaultId),
          updatedAt: Value(now),
        ),
      );
    }
  }

  Future<void> _migrateProductLocationAssignmentsV6() async {
    const uuid = Uuid();
    final now = DateTime.now();
    final allProducts = await select(products).get();
    for (final product in allProducts) {
      final primaryId = product.primaryLocationId;
      if (primaryId == null || primaryId.isEmpty) {
        continue;
      }

      await into(productLocationAssignments).insert(
        ProductLocationAssignmentsCompanion.insert(
          id: uuid.v4(),
          productId: product.id,
          locationId: primaryId,
          updatedAt: now,
          syncStatus: const Value('synced'),
        ),
      );
    }
  }

  Future<void> _migrateProductStockByLocationV7() async {
    const uuid = Uuid();
    final now = DateTime.now();

    var defaultLocation =
        await (select(storageLocations)..where(
              (row) => row.code.upper().equals(
                StorageLocationDao.defaultLocationCode,
              ),
            ))
            .getSingleOrNull();
    defaultLocation ??=
        await (select(storageLocations)
              ..orderBy([
                (row) => OrderingTerm.asc(row.sortOrder),
                (row) => OrderingTerm.asc(row.code),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (defaultLocation == null) {
      return;
    }

    final defaultId = defaultLocation.id;
    final allProducts = await select(products).get();
    for (final product in allProducts) {
      if (product.tracksExpiry || product.stock <= 0) {
        continue;
      }

      final sumExp = productStockByLocation.quantity.sum();
      final sumQuery = selectOnly(productStockByLocation)
        ..addColumns([sumExp])
        ..where(productStockByLocation.productId.equals(product.id));
      final sumRow = await sumQuery.getSingle();
      final locationSum = sumRow.read(sumExp) ?? 0;
      if (locationSum == product.stock) {
        continue;
      }

      final locationId = product.primaryLocationId ?? defaultId;
      final delta = product.stock - locationSum;
      if (delta > 0) {
        final existing =
            await (select(productStockByLocation)..where(
                  (row) =>
                      row.productId.equals(product.id) &
                      row.locationId.equals(locationId),
                ))
                .getSingleOrNull();
        if (existing == null) {
          await into(productStockByLocation).insert(
            ProductStockByLocationCompanion.insert(
              id: uuid.v4(),
              productId: product.id,
              locationId: locationId,
              quantity: Value(delta),
              updatedAt: now,
              syncStatus: const Value('pending'),
            ),
          );
        } else {
          await (update(
            productStockByLocation,
          )..where((row) => row.id.equals(existing.id))).write(
            ProductStockByLocationCompanion(
              quantity: Value(existing.quantity + delta),
              updatedAt: Value(now),
              syncStatus: const Value('pending'),
            ),
          );
        }
      }
    }
  }

  Future<void> _migrateProductBatchStockV8() async {
    const uuid = Uuid();
    final now = DateTime.now();

    var defaultLocation =
        await (select(storageLocations)..where(
              (row) => row.code.upper().equals(
                StorageLocationDao.defaultLocationCode,
              ),
            ))
            .getSingleOrNull();
    defaultLocation ??=
        await (select(storageLocations)
              ..orderBy([
                (row) => OrderingTerm.asc(row.sortOrder),
                (row) => OrderingTerm.asc(row.code),
              ])
              ..limit(1))
            .getSingleOrNull();

    final today = DateTime(now.year, now.month, now.day);
    final allProducts = await select(products).get();
    for (final product in allProducts) {
      if (!product.tracksExpiry) {
        continue;
      }

      final countExp = productBatches.id.count();
      final countQuery = selectOnly(productBatches)
        ..addColumns([countExp])
        ..where(productBatches.productId.equals(product.id));
      final batchCountRow = await countQuery.getSingle();
      final batchCount = batchCountRow.read(countExp) ?? 0;

      final sumExp = productBatches.quantity.sum();
      final nonExpiredQuery = selectOnly(productBatches)
        ..addColumns([sumExp])
        ..where(
          productBatches.productId.equals(product.id) &
              productBatches.quantity.isBiggerThanValue(0) &
              productBatches.expiryDate.isBiggerOrEqualValue(today),
        );
      var sellable = (await nonExpiredQuery.getSingle()).read(sumExp) ?? 0;

      if (sellable == 0 &&
          batchCount == 0 &&
          product.stock > 0 &&
          defaultLocation != null) {
        await into(productBatches).insert(
          ProductBatchesCompanion.insert(
            id: uuid.v4(),
            productId: product.id,
            quantity: Value(product.stock),
            expiryDate: today.add(
              Duration(days: product.defaultShelfLifeDays ?? 7),
            ),
            receivedAt: now,
            locationId: Value(product.primaryLocationId ?? defaultLocation.id),
            createdAt: now,
            updatedAt: now,
            syncStatus: const Value('pending'),
          ),
        );
        sellable = product.stock;
      }

      await (update(products)..where((row) => row.id.equals(product.id))).write(
        ProductsCompanion(
          stock: Value(sellable),
          updatedAt: Value(now),
          syncStatus: const Value('pending'),
        ),
      );
    }
  }

  Future<void> _migrateCategorySortOrderV9() async {
    final rows = await (select(
      categories,
    )..orderBy([(row) => OrderingTerm.asc(row.name)])).get();
    for (var index = 0; index < rows.length; index++) {
      await (update(categories)..where((row) => row.id.equals(rows[index].id)))
          .write(CategoriesCompanion(sortOrder: Value(index)));
    }
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'pos_app',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}

/// Skips columns that already exist, either because [createTable] made them
/// earlier in the same upgrade or because an interrupted upgrade left them.
class _IdempotentMigrator extends Migrator {
  _IdempotentMigrator(super.database);

  @override
  Future<void> addColumn(
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    final existing = await database
        .customSelect(
          'SELECT 1 FROM pragma_table_info(?) WHERE name = ?',
          variables: [
            Variable<String>(table.actualTableName),
            Variable<String>(column.name),
          ],
        )
        .getSingleOrNull();
    if (existing != null) {
      return;
    }
    await super.addColumn(table, column);
  }
}
