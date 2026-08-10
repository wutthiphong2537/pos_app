import '../../domain/entities/staff_session.dart';

abstract interface class StaffSessionRepository {
  Future<StaffSession?> getSession();

  Future<void> saveSession(StaffSession session);

  Future<void> clearSession();
}
