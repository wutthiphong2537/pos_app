import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../models/money_service_settings_seed.dart';
import '../tables/money_service_orders.dart';
import '../tables/money_service_settings.dart';
import '../tables/sync_outbox.dart';

part 'money_service_dao.g.dart';

@DriftAccessor(tables: [MoneyServiceSettings, MoneyServiceOrders, SyncOutbox])
class MoneyServiceDao extends DatabaseAccessor<AppDatabase>
    with _$MoneyServiceDaoMixin {
  MoneyServiceDao(super.db);

  static const settingsRowId = MoneyServiceSettingsSeed.settingsRowId;

  Future<MoneyServiceSetting?> getSettings() => (select(
    moneyServiceSettings,
  )..where((row) => row.id.equals(settingsRowId))).getSingleOrNull();

  Future<void> upsertSettings(MoneyServiceSettingsCompanion row) =>
      into(moneyServiceSettings).insertOnConflictUpdate(row);

  Future<MoneyServiceOrder?> findOrderById(String id) => (select(
    moneyServiceOrders,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  /// Orders with [createdAt] in `[fromInclusive, toExclusive)`.
  Stream<List<MoneyServiceOrder>> watchOrdersCreatedBetween({
    required DateTime fromInclusive,
    required DateTime toExclusive,
  }) {
    return (select(moneyServiceOrders)
          ..where(
            (row) =>
                row.createdAt.isBiggerOrEqualValue(fromInclusive) &
                row.createdAt.isSmallerThanValue(toExclusive),
          )
          ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
        .watch();
  }

  Future<int> nextOrderSeq() async {
    final maxExp = moneyServiceOrders.orderSeq.max();
    final row = await (selectOnly(
      moneyServiceOrders,
    )..addColumns([maxExp])).getSingle();
    return (row.read(maxExp) ?? 0) + 1;
  }

  static String formatOrderNo(int seq) => 'MS${seq.toString().padLeft(6, '0')}';

  Future<void> insertOrderWithOutbox({
    required MoneyServiceOrdersCompanion order,
    required SyncOutboxCompanion outboxEntry,
  }) {
    return transaction(() async {
      await into(moneyServiceOrders).insert(order);
      await into(syncOutbox).insert(outboxEntry);
    });
  }

  Future<void> markOrderSynced(String orderId) async {
    await (update(moneyServiceOrders)..where((row) => row.id.equals(orderId)))
        .write(const MoneyServiceOrdersCompanion(syncStatus: Value('synced')));
  }

  Future<void> applyRemoteStatus(String orderId, String status) async {
    await (update(
      moneyServiceOrders,
    )..where((row) => row.id.equals(orderId))).write(
      MoneyServiceOrdersCompanion(
        status: Value(status),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('synced'),
      ),
    );
  }
}
