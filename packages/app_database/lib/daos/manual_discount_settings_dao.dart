import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/manual_discount_settings.dart';

part 'manual_discount_settings_dao.g.dart';

@DriftAccessor(tables: [ManualDiscountSettings])
class ManualDiscountSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$ManualDiscountSettingsDaoMixin {
  ManualDiscountSettingsDao(super.db);

  static const settingsRowId = 'manual_discount';

  Future<ManualDiscountSetting?> getSettings() => (select(
    manualDiscountSettings,
  )..where((row) => row.id.equals(settingsRowId))).getSingleOrNull();

  Future<void> upsertSettings(ManualDiscountSettingsCompanion row) =>
      into(manualDiscountSettings).insertOnConflictUpdate(row);
}
