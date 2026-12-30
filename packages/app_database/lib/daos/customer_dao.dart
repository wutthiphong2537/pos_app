import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/customers.dart';
import '../tables/loyalty_settings.dart';

part 'customer_dao.g.dart';

@DriftAccessor(tables: [Customers, LoyaltySettings])
class CustomerDao extends DatabaseAccessor<AppDatabase>
    with _$CustomerDaoMixin {
  CustomerDao(super.db);

  static const loyaltySettingsRowId = 'loyalty';

  Future<List<Customer>> searchActive({required String query, int limit = 30}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return (select(customers)
            ..where((row) => row.isActive.equals(true))
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])
            ..limit(limit))
          .get();
    }
    return (select(customers)
          ..where(
            (row) =>
                row.isActive.equals(true) &
                (row.phone.lower().contains(q) |
                    row.name.lower().contains(q) |
                    row.code.lower().contains(q)),
          )
          ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])
          ..limit(limit))
        .get();
  }

  Future<Customer?> findById(String id) =>
      (select(customers)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<Customer>> listAll() => select(customers).get();

  Future<List<Customer>> searchMembers({
    required String query,
    int limit = 200,
  }) {
    final q = query.trim().toLowerCase();
    final statement = select(customers)
      ..orderBy([(row) => OrderingTerm.asc(row.name)])
      ..limit(limit);
    if (q.isNotEmpty) {
      statement.where(
        (row) =>
            row.phone.lower().contains(q) |
            row.name.lower().contains(q) |
            row.code.lower().contains(q),
      );
    }
    return statement.get();
  }

  Future<Customer?> findActiveByCode(String code) {
    final normalized = code.trim();
    if (normalized.isEmpty) {
      return Future<Customer?>.value();
    }
    return (select(customers)
          ..where(
            (row) => row.isActive.equals(true) & row.code.equals(normalized),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> upsert(CustomersCompanion row) =>
      into(customers).insertOnConflictUpdate(row);

  Future<void> updatePointsBalance(String id, int pointsBalance) =>
      (update(customers)..where((row) => row.id.equals(id))).write(
        CustomersCompanion(
          pointsBalance: Value(pointsBalance),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );

  Future<LoyaltySetting?> getLoyaltySettings() => (select(
    loyaltySettings,
  )..where((row) => row.id.equals(loyaltySettingsRowId))).getSingleOrNull();

  Future<void> upsertLoyaltySettings(LoyaltySettingsCompanion row) =>
      into(loyaltySettings).insertOnConflictUpdate(row);

  Stream<LoyaltySetting?> watchLoyaltySettings() => (select(
    loyaltySettings,
  )..where((row) => row.id.equals(loyaltySettingsRowId))).watchSingleOrNull();
}
