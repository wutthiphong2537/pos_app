import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:common/common.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:injectable/injectable.dart';

import '../domain/cloud_account_service.dart';
import '../domain/entities/cloud_account.dart';

@LazySingleton(as: CloudAccountService)
class FirebaseCloudAccountService implements CloudAccountService {
  FirebaseCloudAccountService(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Last loaded Firestore profile for the signed-in uid (PIN unlock / UI).
  CloudAccount? _cached;

  @override
  CloudAccount? get currentAccount {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      _cached = null;
      return null;
    }
    if (_cached?.uid == user.uid) return _cached;
    return null;
  }

  @override
  Stream<CloudAccount?> get accountStream =>
      _auth.userChanges().asyncMap((User? user) async {
        if (user == null || user.isAnonymous) {
          _cached = null;
          return null;
        }
        if (_cached?.uid == user.uid) return _cached;
        return _loadAccount(user);
      });

  @override
  Future<CloudAccount?> restoreSession() async {
    try {
      final user = await _auth.authStateChanges().first.timeout(
        const Duration(seconds: 3),
      );
      return _loadAccount(user);
    } on TimeoutException {
      return _loadAccount(_auth.currentUser);
    }
  }

  @override
  Future<CloudAccount> signIn({
    required String email,
    required String password,
  }) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty || password.isEmpty) {
      throw const CloudAccountException('กรุณากรอกอีเมลและรหัสผ่าน');
    }

    final User user;
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: trimmed,
        password: password,
      );
      user = credential.user!;
    } on FirebaseAuthException catch (error) {
      throw CloudAccountException(_authMessage(error.code));
    }

    try {
      return await _requireStaffAccount(user, fallbackEmail: trimmed);
    } on CloudAccountException {
      await _auth.signOut();
      _cached = null;
      rethrow;
    }
  }

  static const _approvalAppName = 'managerApproval';

  @override
  Future<CloudAccount> verifyManagerCredentials({
    required String email,
    required String password,
  }) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty || password.isEmpty) {
      throw const CloudAccountException('กรุณากรอกอีเมลและรหัสผ่านผู้จัดการ');
    }

    FirebaseApp app;
    try {
      app = Firebase.app(_approvalAppName);
    } on Object {
      app = await Firebase.initializeApp(
        name: _approvalAppName,
        options: Firebase.app().options,
      );
    }

    final auth = FirebaseAuth.instanceFor(app: app);
    final firestore = FirebaseFirestore.instanceFor(app: app);

    try {
      final User user;
      try {
        final credential = await auth.signInWithEmailAndPassword(
          email: trimmed,
          password: password,
        );
        user = credential.user!;
      } on FirebaseAuthException catch (error) {
        throw CloudAccountException(_authMessage(error.code));
      }

      await user.getIdToken();
      final profile = (await firestore.doc('users/${user.uid}').get()).data();
      final reason = switch (profile) {
        null => 'ไม่พบโปรไฟล์ users/{uid} ของบัญชีนี้',
        _ when profile['active'] != true => 'บัญชีนี้ถูกปิดใช้งาน',
        _ when profile['role'] != 'manager' =>
          'ต้องใช้บัญชีผู้จัดการเพื่ออนุมัติส่วนลด',
        _ => null,
      };
      if (reason != null) {
        throw CloudAccountException(reason);
      }

      final emailFromProfile = (profile!['email'] as String?)?.trim();
      final displayName = (profile['displayName'] as String?)?.trim();
      return CloudAccount(
        uid: user.uid,
        email: (emailFromProfile != null && emailFromProfile.isNotEmpty)
            ? emailFromProfile
            : (user.email ?? trimmed),
        displayName: (displayName != null && displayName.isNotEmpty)
            ? displayName
            : (user.email ?? trimmed),
        role: StaffRole.manager,
      );
    } on FirebaseException catch (error) {
      throw CloudAccountException(
        _profileReadMessage(_normalizeFirestoreCode(error.code)),
      );
    } finally {
      await auth.signOut();
    }
  }

  @override
  Future<void> signOut() async {
    _cached = null;
    await _auth.signOut();
  }

  Future<CloudAccount?> _loadAccount(User? user) async {
    if (user == null || user.isAnonymous) {
      _cached = null;
      return null;
    }
    if (_cached?.uid == user.uid) return _cached;
    try {
      return await _requireStaffAccount(user, fallbackEmail: user.email ?? '');
    } on CloudAccountException {
      // Session is present but profile is invalid — treat as signed out locally.
      _cached = null;
      return null;
    }
  }

  Future<CloudAccount> _requireStaffAccount(
    User user, {
    required String fallbackEmail,
  }) async {
    // Ensure Firestore sees the signed-in token (race after sign-in/out).
    await user.getIdToken();

    final profile = await _readUserProfile(user.uid);
    final roleRaw = profile?['role'];
    final roleOk = roleRaw == 'manager' || roleRaw == 'cashier';

    final reason = switch (profile) {
      null => 'ไม่พบโปรไฟล์ users/{uid} ของบัญชีนี้',
      _ when profile['active'] != true => 'บัญชีนี้ถูกปิดใช้งาน',
      _ when !roleOk => 'บัญชีนี้ไม่มีสิทธิ์เข้าใช้แท็บเล็ต',
      _ => null,
    };
    if (reason != null) {
      throw CloudAccountException(reason);
    }

    final email = (profile!['email'] as String?)?.trim();
    final displayName = (profile['displayName'] as String?)?.trim();
    final account = CloudAccount(
      uid: user.uid,
      email: (email != null && email.isNotEmpty)
          ? email
          : (user.email ?? fallbackEmail),
      displayName: (displayName != null && displayName.isNotEmpty)
          ? displayName
          : (user.email ?? fallbackEmail),
      role: StaffRole.fromString(roleRaw as String),
    );
    _cached = account;
    return account;
  }

  Future<Map<String, dynamic>?> _readUserProfile(String uid) async {
    FirebaseException? lastError;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        return (await _firestore.doc('users/$uid').get()).data();
      } on FirebaseException catch (error) {
        lastError = error;
        final code = _normalizeFirestoreCode(error.code);
        final retryable =
            code == 'unavailable' ||
            code == 'deadline-exceeded' ||
            code == 'aborted' ||
            code == 'permission-denied';
        if (!retryable || attempt == 1) {
          throw CloudAccountException(_profileReadMessage(code));
        }
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await _auth.currentUser?.getIdToken(true);
      }
    }
    throw CloudAccountException(
      _profileReadMessage(_normalizeFirestoreCode(lastError?.code ?? '')),
    );
  }

  String _normalizeFirestoreCode(String code) {
    const prefix = 'cloud-firestore/';
    return code.startsWith(prefix) ? code.substring(prefix.length) : code;
  }

  String _profileReadMessage(String code) => switch (code) {
    'permission-denied' =>
      'อ่านโปรไฟล์ไม่ได้ — ตรวจว่า deploy Firestore rules ล่าสุดแล้ว',
    'unavailable' ||
    'deadline-exceeded' => 'เชื่อมต่อ Firestore ไม่ได้ ตรวจเน็ตแล้วลองใหม่',
    'unauthenticated' => 'เซสชันหมดอายุ กรุณาเข้าสู่ระบบอีกครั้ง',
    _ => 'อ่านโปรไฟล์ไม่สำเร็จ ลองใหม่อีกครั้ง ($code)',
  };

  String _authMessage(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'อีเมลหรือรหัสผ่านไม่ถูกต้อง',
    'invalid-email' => 'รูปแบบอีเมลไม่ถูกต้อง',
    'user-disabled' => 'บัญชีนี้ถูกปิดใช้งาน',
    'too-many-requests' =>
      'ลองเข้าสู่ระบบผิดหลายครั้ง กรุณารอสักครู่แล้วลองใหม่',
    'network-request-failed' => 'เชื่อมต่ออินเทอร์เน็ตไม่ได้',
    'operation-not-allowed' =>
      'ยังไม่ได้เปิด Email/Password ใน Firebase Console',
    _ => 'เข้าสู่ระบบไม่สำเร็จ ($code)',
  };
}
