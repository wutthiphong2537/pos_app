import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../daos/category_dao.dart';
import '../daos/product_dao.dart';
import '../daos/sale_dao.dart';
import '../daos/staff_dao.dart';
import '../daos/sync_entity_dao.dart';
import '../daos/sync_outbox_dao.dart';
import '../tables/categories.dart';
import '../tables/products.dart';
import '../tables/sale_items.dart';
import '../tables/sales.dart';
import '../tables/staff.dart';
import '../tables/stock_movements.dart';
import '../tables/sync_outbox.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    Products,
    Sales,
    SaleItems,
    StockMovements,
    SyncOutbox,
    Staff,
  ],
  daos: [
    CategoryDao,
    ProductDao,
    SaleDao,
    StaffDao,
    SyncOutboxDao,
    SyncEntityDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) => m.createAll(),
        onUpgrade: (Migrator m, int from, int to) async {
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
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'pos_app',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}
