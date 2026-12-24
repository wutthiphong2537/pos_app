import 'dart:async';

import 'package:app_event_bus/app_event_bus.dart';
import 'package:app_session/app_session.dart';
import 'package:app_sync/app_sync.dart';
import 'package:authentication/data/repositories/auth_repository_impl.dart';
import 'package:authentication/domain/entities/auth_gate.dart';
import 'package:authentication/domain/repositories/device_pin_store.dart';
import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _MemoryPinStore pinStore;
  late _MemorySession session;
  late _FakeCloud cloud;
  late _FakeBus bus;
  late AuthRepositoryImpl repository;

  AuthRepositoryImpl buildRepository() {
    return AuthRepositoryImpl(cloud, pinStore, session, bus);
  }

  setUp(() {
    pinStore = _MemoryPinStore();
    session = _MemorySession();
    cloud = _FakeCloud();
    bus = _FakeBus();
    repository = buildRepository();
  });

  test('signed out when there is no cloud account', () async {
    expect(await repository.currentGate(), AuthGate.signedOut);
  });

  test('email login without a pin asks to set one', () async {
    final gate = await repository.signInWithEmail(
      email: 'manager@shop.com',
      password: 'secret',
    );

    expect(gate, AuthGate.needsPinSetup);
    expect(session.session, isNull);
    expect(await repository.currentGate(), AuthGate.needsPinSetup);
  });

  test(
    'setting a pin unlocks and a new process asks for the pin only',
    () async {
      await repository.signInWithEmail(
        email: 'manager@shop.com',
        password: 'secret',
      );
      final unlocked = await repository.setDevicePin('1234');

      expect(unlocked.role, StaffRole.manager);
      expect(unlocked.name, 'ผู้จัดการทดสอบ');
      expect(await repository.currentGate(), AuthGate.unlocked);

      final restarted = buildRepository();
      expect(await restarted.currentGate(), AuthGate.locked);
      expect(
        () => restarted.unlockWithPin('0000'),
        throwsA(
          isA<UnknownException>().having(
            (error) => error.message,
            'message',
            'PIN ไม่ถูกต้อง',
          ),
        ),
      );
      expect(await restarted.currentGate(), AuthGate.locked);

      final sessionAfterPin = await restarted.unlockWithPin('1234');
      expect(sessionAfterPin.staffId, 'uid-1');
      expect(await restarted.currentGate(), AuthGate.unlocked);
    },
  );

  test('email login reuses the saved pin and opens the app', () async {
    await repository.signInWithEmail(
      email: 'manager@shop.com',
      password: 'secret',
    );
    await repository.setDevicePin('1234');
    await repository.signOut();

    final again = buildRepository();
    final gate = await again.signInWithEmail(
      email: 'manager@shop.com',
      password: 'secret',
    );

    expect(gate, AuthGate.unlocked);
    expect(await again.currentGate(), AuthGate.unlocked);
  });

  test('sign out returns to the email screen and keeps the pin', () async {
    await repository.signInWithEmail(
      email: 'manager@shop.com',
      password: 'secret',
    );
    await repository.setDevicePin('1234');
    await repository.signOut();

    expect(await repository.currentGate(), AuthGate.signedOut);
    expect(session.session, isNull);
    expect(bus.events, contains(isA<SessionCleared>()));
    expect(await pinStore.matchesUid('uid-1'), isTrue);
  });
}

class _MemoryPinStore implements DevicePinStore {
  String? uid;
  String? hash;

  @override
  Future<bool> matchesUid(String uid) async =>
      this.uid == uid && hash != null && hash!.isNotEmpty;

  @override
  Future<String?> readHash() async => hash;

  @override
  Future<String?> readUid() async => uid;

  @override
  Future<void> save({required String uid, required String hash}) async {
    this.uid = uid;
    this.hash = hash;
  }
}

class _MemorySession implements StaffSessionRepository {
  StaffSession? session;

  @override
  Future<void> clearSession() async => session = null;

  @override
  Future<StaffSession?> getSession() async => session;

  @override
  Future<void> saveSession(StaffSession session) async {
    this.session = session;
  }
}

class _FakeCloud implements CloudAccountService {
  CloudAccount? account;

  @override
  CloudAccount? get currentAccount => account;

  @override
  Stream<CloudAccount?> get accountStream => Stream.value(account);

  @override
  Future<CloudAccount?> restoreSession() async => account;

  @override
  Future<CloudAccount> signIn({
    required String email,
    required String password,
  }) async {
    account = CloudAccount(
      uid: 'uid-1',
      email: email.trim(),
      displayName: 'ผู้จัดการทดสอบ',
      role: StaffRole.manager,
    );
    return account!;
  }

  @override
  Future<CloudAccount> verifyManagerCredentials({
    required String email,
    required String password,
  }) {
    return signIn(email: email, password: password);
  }

  @override
  Future<void> signOut() async => account = null;
}

class _FakeBus implements AppEventBus {
  final events = <AppEvent>[];

  @override
  void fire(AppEvent event) => events.add(event);

  @override
  Stream<T> on<T extends AppEvent>() => const Stream.empty();
}
