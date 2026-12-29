// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laundry_dao.dart';

// ignore_for_file: type=lint
mixin _$LaundryDaoMixin on DatabaseAccessor<AppDatabase> {
  $LaundryServicesTable get laundryServices => attachedDatabase.laundryServices;
  $LaundryCardsTable get laundryCards => attachedDatabase.laundryCards;
  $SalesTable get sales => attachedDatabase.sales;
  LaundryDaoManager get managers => LaundryDaoManager(this);
}

class LaundryDaoManager {
  final _$LaundryDaoMixin _db;
  LaundryDaoManager(this._db);
  $$LaundryServicesTableTableManager get laundryServices =>
      $$LaundryServicesTableTableManager(
        _db.attachedDatabase,
        _db.laundryServices,
      );
  $$LaundryCardsTableTableManager get laundryCards =>
      $$LaundryCardsTableTableManager(_db.attachedDatabase, _db.laundryCards);
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db.attachedDatabase, _db.sales);
}
