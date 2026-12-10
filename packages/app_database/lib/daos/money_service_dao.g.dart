// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'money_service_dao.dart';

// ignore_for_file: type=lint
mixin _$MoneyServiceDaoMixin on DatabaseAccessor<AppDatabase> {
  $MoneyServiceSettingsTable get moneyServiceSettings =>
      attachedDatabase.moneyServiceSettings;
  $MoneyServiceOrdersTable get moneyServiceOrders =>
      attachedDatabase.moneyServiceOrders;
  $SyncOutboxTable get syncOutbox => attachedDatabase.syncOutbox;
  MoneyServiceDaoManager get managers => MoneyServiceDaoManager(this);
}

class MoneyServiceDaoManager {
  final _$MoneyServiceDaoMixin _db;
  MoneyServiceDaoManager(this._db);
  $$MoneyServiceSettingsTableTableManager get moneyServiceSettings =>
      $$MoneyServiceSettingsTableTableManager(
        _db.attachedDatabase,
        _db.moneyServiceSettings,
      );
  $$MoneyServiceOrdersTableTableManager get moneyServiceOrders =>
      $$MoneyServiceOrdersTableTableManager(
        _db.attachedDatabase,
        _db.moneyServiceOrders,
      );
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db.attachedDatabase, _db.syncOutbox);
}
