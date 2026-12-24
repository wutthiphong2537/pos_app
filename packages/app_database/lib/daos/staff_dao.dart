import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/staff.dart';

part 'staff_dao.g.dart';

/// Local `staff` table is retained for schema compatibility only.
/// App login uses Firebase `users/{uid}` — no seeded mock PIN users.
@DriftAccessor(tables: [Staff])
class StaffDao extends DatabaseAccessor<AppDatabase> with _$StaffDaoMixin {
  StaffDao(super.db);

  Future<StaffData?> findById(String id) =>
      (select(staff)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<StaffData>> getAllActive() =>
      (select(staff)
            ..where((row) => row.isActive.equals(true))
            ..orderBy([(row) => OrderingTerm.asc(row.name)]))
          .get();
}
