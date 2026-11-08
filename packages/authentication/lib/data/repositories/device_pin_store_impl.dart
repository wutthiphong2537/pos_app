import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/device_pin_store.dart';

@LazySingleton(as: DevicePinStore)
class DevicePinStoreImpl implements DevicePinStore {
  DevicePinStoreImpl(this._preferences);

  static const _uidKey = 'device_pin_uid';
  static const _hashKey = 'device_pin_hash';

  final SharedPreferences _preferences;

  @override
  Future<bool> matchesUid(String uid) async {
    final storedUid = await readUid();
    final hash = await readHash();
    return storedUid == uid && hash != null && hash.isNotEmpty;
  }

  @override
  Future<String?> readUid() async => _preferences.getString(_uidKey);

  @override
  Future<String?> readHash() async => _preferences.getString(_hashKey);

  @override
  Future<void> save({required String uid, required String hash}) async {
    await _preferences.setString(_uidKey, uid);
    await _preferences.setString(_hashKey, hash);
  }
}
