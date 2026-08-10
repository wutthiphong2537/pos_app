import 'package:app_database/app_database.dart' as db;
import 'package:app_event_bus/app_event_bus.dart';
import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../../domain/repositories/auth_repository.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._staffDao,
    this._staffSessionRepository,
    this._eventBus,
  );

  final db.StaffDao _staffDao;
  final StaffSessionRepository _staffSessionRepository;
  final AppEventBus _eventBus;

  @override
  Future<void> ensureDefaultStaff() {
    return _staffDao.seedDefaultsIfEmpty(
      managerPinHash: PinHasher.hash('1234'),
      cashierPinHash: PinHasher.hash('0000'),
    );
  }

  @override
  Future<StaffSession> loginWithPin(String pin) async {
    await ensureDefaultStaff();

    final pinHash = PinHasher.hash(pin);
    final staff = await _staffDao.findByPinHash(pinHash);
    if (staff == null) {
      throw const UnknownException(message: 'PIN ไม่ถูกต้อง');
    }

    final session = StaffSession(
      staffId: staff.id,
      name: staff.name,
      role: StaffRole.fromString(staff.role),
    );
    await _staffSessionRepository.saveSession(session);
    _eventBus.fire(const UserLoggedIn());
    return session;
  }
}
