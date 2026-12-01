import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/remembered_login_store.dart';

@LazySingleton(as: RememberedLoginStore)
class RememberedLoginStoreImpl implements RememberedLoginStore {
  RememberedLoginStoreImpl(this._preferences);

  static const _flagKey = 'login_remember_me';
  static const _emailKey = 'login_remember_email';

  final SharedPreferences _preferences;

  @override
  Future<bool> readRememberMe() async =>
      _preferences.getBool(_flagKey) ?? false;

  @override
  Future<String?> readEmail() async => _preferences.getString(_emailKey);

  @override
  Future<void> saveEmail(String email) async {
    await _preferences.setBool(_flagKey, true);
    await _preferences.setString(_emailKey, email.trim());
  }

  @override
  Future<void> clear() async {
    await _preferences.setBool(_flagKey, false);
    await _preferences.remove(_emailKey);
  }
}
