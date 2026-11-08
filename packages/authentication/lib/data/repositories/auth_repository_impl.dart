import 'package:app_event_bus/app_event_bus.dart';
import 'package:app_session/app_session.dart';
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/auth_gate.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/device_pin_store.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._cloudAccountService,
    this._devicePinStore,
    this._staffSessionRepository,
    this._eventBus,
  );

  final CloudAccountService _cloudAccountService;
  final DevicePinStore _devicePinStore;
  final StaffSessionRepository _staffSessionRepository;
  final AppEventBus _eventBus;

  bool _unlocked = false;

  @override
  Future<AuthGate> currentGate() async {
    final account = await _restoreAccount();
    if (account == null) {
      _unlocked = false;
      return AuthGate.signedOut;
    }
    if (!await _devicePinStore.matchesUid(account.uid)) {
      _unlocked = false;
      return AuthGate.needsPinSetup;
    }
    if (!_unlocked) {
      return AuthGate.locked;
    }
    return AuthGate.unlocked;
  }

  @override
  Future<AuthGate> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final account = await _signIn(email: email, password: password);
    if (await _devicePinStore.matchesUid(account.uid)) {
      await _openSession(account);
      return AuthGate.unlocked;
    }
    _unlocked = false;
    return AuthGate.needsPinSetup;
  }

  @override
  Future<StaffSession> setDevicePin(String pin) async {
    _validatePin(pin);
    final account = await _requireAccount();
    await _devicePinStore.save(uid: account.uid, hash: PinHasher.hash(pin));
    return _openSession(account);
  }

  @override
  Future<StaffSession> unlockWithPin(String pin) async {
    final account = await _requireAccount();
    final storedUid = await _devicePinStore.readUid();
    final storedHash = await _devicePinStore.readHash();
    if (storedUid != account.uid || storedHash != PinHasher.hash(pin)) {
      throw const UnknownException(message: 'PIN ไม่ถูกต้อง');
    }
    return _openSession(account);
  }

  @override
  Future<void> signOut() async {
    _unlocked = false;
    await _staffSessionRepository.clearSession();
    try {
      await _cloudAccountService.signOut();
    } catch (_) {
      // Local lock is already cleared. The next gate read stays signed out.
    }
    _eventBus.fire(const SessionCleared(reason: SessionClearReason.logout));
  }

  Future<CloudAccount> _signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _cloudAccountService.signIn(
        email: email,
        password: password,
      );
    } on CloudAccountException catch (error) {
      throw UnknownException(message: error.message);
    }
  }

  Future<CloudAccount?> _restoreAccount() async {
    try {
      return await _cloudAccountService.restoreSession();
    } catch (_) {
      return null;
    }
  }

  Future<CloudAccount> _requireAccount() async {
    final account = await _restoreAccount();
    if (account == null) {
      throw const UnknownException(message: 'กรุณาเข้าสู่ระบบด้วยอีเมลก่อน');
    }
    return account;
  }

  void _validatePin(String pin) {
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      throw const UnknownException(message: 'PIN ต้องเป็นตัวเลข 4 หลัก');
    }
  }

  Future<StaffSession> _openSession(CloudAccount account) async {
    final session = StaffSession(
      staffId: account.uid,
      name: account.displayName,
      role: account.role,
    );
    await _staffSessionRepository.saveSession(session);
    _unlocked = true;
    _eventBus.fire(const UserLoggedIn());
    return session;
  }
}
