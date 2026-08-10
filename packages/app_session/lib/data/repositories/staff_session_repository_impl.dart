import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/staff_session.dart';
import '../../domain/repositories/staff_session_repository.dart';

@LazySingleton(as: StaffSessionRepository)
class StaffSessionRepositoryImpl implements StaffSessionRepository {
  StaffSessionRepositoryImpl(this._preferences);

  static const _sessionKey = 'staff_session';

  final SharedPreferences _preferences;

  @override
  Future<StaffSession?> getSession() async {
    final raw = _preferences.getString(_sessionKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    return StaffSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> saveSession(StaffSession session) {
    return _preferences.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  @override
  Future<void> clearSession() {
    return _preferences.remove(_sessionKey);
  }
}
