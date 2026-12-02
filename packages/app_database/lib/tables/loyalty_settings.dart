import 'package:drift/drift.dart';

/// Single-row cache of Firestore `stores/{storeId}/settings/loyalty`.
class LoyaltySettings extends Table {
  TextColumn get id => text()();
  BoolColumn get earnEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get earnBahtPerPoint =>
      integer().withDefault(const Constant(25))();
  BoolColumn get redeemEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get redeemBahtPerPoint =>
      integer().withDefault(const Constant(1))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
