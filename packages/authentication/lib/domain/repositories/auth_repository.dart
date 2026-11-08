import 'package:app_session/app_session.dart';

import '../entities/auth_gate.dart';

abstract interface class AuthRepository {
  Future<AuthGate> currentGate();

  Future<AuthGate> signInWithEmail({
    required String email,
    required String password,
  });

  Future<StaffSession> setDevicePin(String pin);

  Future<StaffSession> unlockWithPin(String pin);

  Future<void> signOut();
}
