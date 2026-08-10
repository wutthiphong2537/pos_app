import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/staff.dart';

part 'staff_dao.g.dart';

@DriftAccessor(tables: [Staff])
class StaffDao extends DatabaseAccessor<AppDatabase> with _$StaffDaoMixin {
  StaffDao(super.db);

  static const managerId = 'staff-manager-default';
  static const cashierId = 'staff-cashier-default';

  Future<void> seedDefaultsIfEmpty({
    required String managerPinHash,
    required String cashierPinHash,
  }) async {
    final count = await (select(staff)).get();
    if (count.isNotEmpty) {
      return;
    }

    final now = DateTime.now();
    await batch((batch) {
      batch.insertAll(staff, [
        StaffCompanion.insert(
          id: managerId,
          name: 'ผู้จัดการ',
          pinHash: managerPinHash,
          role: 'manager',
          createdAt: now,
        ),
        StaffCompanion.insert(
          id: cashierId,
          name: 'แคชเชียร์',
          pinHash: cashierPinHash,
          role: 'cashier',
          createdAt: now,
        ),
      ]);
    });
  }

  Future<StaffData?> findByPinHash(String pinHash) => (select(staff)
        ..where(
          (row) => row.pinHash.equals(pinHash) & row.isActive.equals(true),
        ))
      .getSingleOrNull();

  Future<StaffData?> findById(String id) =>
      (select(staff)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<StaffData>> getAllActive() => (select(staff)
        ..where((row) => row.isActive.equals(true))
        ..orderBy([(row) => OrderingTerm.asc(row.name)]))
      .get();
}
