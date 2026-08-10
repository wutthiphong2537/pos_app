import 'package:app_session/app_session.dart';

abstract interface class AuthRepository {
  Future<void> ensureDefaultStaff();

  Future<StaffSession> loginWithPin(String pin);
}
