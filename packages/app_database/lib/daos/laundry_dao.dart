import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/laundry_cards.dart';
import '../tables/laundry_services.dart';
import '../tables/sales.dart';

part 'laundry_dao.g.dart';

@DriftAccessor(tables: [LaundryServices, LaundryCards, Sales])
class LaundryDao extends DatabaseAccessor<AppDatabase> with _$LaundryDaoMixin {
  LaundryDao(super.db);

  Future<List<LaundryService>> listEnabledServices() => (select(
    laundryServices,
  )..where((row) => row.enabled.equals(true))).get();

  Future<List<LaundryService>> listServices() => select(laundryServices).get();

  Future<LaundryService?> findService(String productId) => (select(
    laundryServices,
  )..where((row) => row.productId.equals(productId))).getSingleOrNull();

  Future<List<LaundryCard>> listCards(String customerId) => (select(
    laundryCards,
  )..where((row) => row.customerId.equals(customerId))).get();

  Future<void> replaceServices(List<LaundryServicesCompanion> rows) async {
    await transaction(() async {
      await delete(laundryServices).go();
      for (final row in rows) {
        await into(laundryServices).insert(row);
      }
    });
  }

  Future<void> replaceCardsForCustomer({
    required String customerId,
    required List<LaundryCardsCompanion> rows,
  }) async {
    await transaction(() async {
      await (delete(
        laundryCards,
      )..where((row) => row.customerId.equals(customerId))).go();
      for (final row in rows) {
        await into(laundryCards).insert(row);
      }
    });
  }

  Future<List<Sale>> pendingLaundrySales(String customerId) =>
      (select(sales)..where(
            (row) =>
                row.customerId.equals(customerId) &
                row.status.equals('completed') &
                row.syncStatus.equals('pending'),
          ))
          .get();
}
