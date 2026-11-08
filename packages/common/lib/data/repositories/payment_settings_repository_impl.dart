import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/payment_settings_repository.dart';

@LazySingleton(as: PaymentSettingsRepository)
class PaymentSettingsRepositoryImpl implements PaymentSettingsRepository {
  const PaymentSettingsRepositoryImpl(this._prefs);

  static const _promptPayKey = 'payment_promptpay_id';

  final SharedPreferences _prefs;

  @override
  Future<String?> getPromptPayId() async {
    final value = _prefs.getString(_promptPayKey)?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  @override
  Future<void> savePromptPayId(String? promptPayId) async {
    final trimmed = promptPayId?.trim() ?? '';
    if (trimmed.isEmpty) {
      await _prefs.remove(_promptPayKey);
      return;
    }
    await _prefs.setString(_promptPayKey, trimmed);
  }
}
