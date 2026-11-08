import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/store_settings.dart';
import '../../domain/repositories/store_settings_repository.dart';

@LazySingleton(as: StoreSettingsRepository)
class StoreSettingsRepositoryImpl implements StoreSettingsRepository {
  const StoreSettingsRepositoryImpl(this._prefs);

  static const _storeNameKey = 'store_name';
  static const _branchLabelKey = 'store_branch_label';
  static const _taxIdKey = 'store_tax_id';
  static const _addressKey = 'store_address';
  static const _phoneKey = 'store_phone';
  static const _posCodeKey = 'store_pos_code';
  static const _vatRegisteredKey = 'store_vat_registered';
  static const _vatRateKey = 'store_vat_rate';

  final SharedPreferences _prefs;

  @override
  Future<StoreSettings> getStoreSettings() async {
    const defaults = StoreSettings();
    return StoreSettings(
      storeName: _readString(_storeNameKey) ?? defaults.storeName,
      branchLabel: _readString(_branchLabelKey) ?? defaults.branchLabel,
      taxId: _readString(_taxIdKey) ?? defaults.taxId,
      address: _readString(_addressKey) ?? defaults.address,
      phone: _readString(_phoneKey) ?? defaults.phone,
      posCode: _readString(_posCodeKey) ?? defaults.posCode,
      vatRegistered:
          _prefs.getBool(_vatRegisteredKey) ?? defaults.vatRegistered,
      vatRate: _prefs.getDouble(_vatRateKey) ?? defaults.vatRate,
    );
  }

  @override
  Future<void> saveStoreSettings(StoreSettings settings) async {
    await Future.wait([
      _writeString(_storeNameKey, settings.storeName),
      _writeString(_branchLabelKey, settings.branchLabel),
      _writeString(_taxIdKey, settings.taxId),
      _writeString(_addressKey, settings.address),
      _writeString(_phoneKey, settings.phone),
      _writeString(_posCodeKey, settings.posCode),
      _prefs.setBool(_vatRegisteredKey, settings.vatRegistered),
      _prefs.setDouble(_vatRateKey, settings.vatRate),
    ]);
  }

  String? _readString(String key) {
    final value = _prefs.getString(key)?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  Future<bool> _writeString(String key, String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return _prefs.remove(key);
    }
    return _prefs.setString(key, trimmed);
  }
}
