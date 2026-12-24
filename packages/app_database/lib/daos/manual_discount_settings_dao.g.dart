// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_discount_settings_dao.dart';

// ignore_for_file: type=lint
mixin _$ManualDiscountSettingsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ManualDiscountSettingsTable get manualDiscountSettings =>
      attachedDatabase.manualDiscountSettings;
  ManualDiscountSettingsDaoManager get managers =>
      ManualDiscountSettingsDaoManager(this);
}

class ManualDiscountSettingsDaoManager {
  final _$ManualDiscountSettingsDaoMixin _db;
  ManualDiscountSettingsDaoManager(this._db);
  $$ManualDiscountSettingsTableTableManager get manualDiscountSettings =>
      $$ManualDiscountSettingsTableTableManager(
        _db.attachedDatabase,
        _db.manualDiscountSettings,
      );
}
