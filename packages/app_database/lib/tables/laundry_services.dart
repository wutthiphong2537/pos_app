import 'package:drift/drift.dart';

/// Pull-only cache of Firestore `laundry/default/services/{productId}`.
class LaundryServices extends Table {
  TextColumn get productId => text()();
  TextColumn get name => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  IntColumn get goal => integer().withDefault(const Constant(10))();
  TextColumn get rewardProductId => text().withDefault(const Constant(''))();
  TextColumn get rewardProductName => text().withDefault(const Constant(''))();
  IntColumn get rewardQuantity => integer().withDefault(const Constant(1))();
  TextColumn get color => text().withDefault(const Constant('purple'))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {productId};
}
