import '../entities/store_settings.dart';

abstract interface class StoreSettingsRepository {
  Future<StoreSettings> getStoreSettings();

  Future<void> saveStoreSettings(StoreSettings settings);
}
