import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:common/common.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
      return await _requireManagerAccount(user, fallbackEmail: trimmed);
    } on CloudAccountException {
      await _auth.signOut();
      _cached = null;
      rethrow;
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
      return await _requireManagerAccount(
        user,
        fallbackEmail: user.email ?? '',
      );
    } on CloudAccountException {
      // Session is present but profile is invalid — treat as signed out locally.
      _cached = null;
      return null;
    }
  }

  Future<CloudAccount> _requireManagerAccount(
    User user, {
    required String fallbackEmail,
  }) async {
    final Map<String, dynamic>? profile;
    try {
      profile = (await _firestore.doc('users/${user.uid}').get()).data();
    } on FirebaseException catch (error) {
      throw CloudAccountException(
        error.code == 'permission-denied'
            ? 'อ่านโปรไฟล์ไม่ได้ — ตรวจว่า deploy Firestore rules ล่าสุดแล้ว'
            : 'อ่านโปรไฟล์ไม่สำเร็จ ลองใหม่อีกครั้ง',
      );
    }

    final reason = switch (profile) {
      null => 'ไม่พบโปรไฟล์ users/{uid} ของบัญชีนี้',
      _ when profile['active'] != true => 'บัญชีนี้ถูกปิดใช้งาน',
      _ when profile['role'] != 'manager' =>
        'แท็บเล็ตต้องเข้าสู่ระบบด้วยบัญชีผู้จัดการ',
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
      role: StaffRole.manager,
    );
    _cached = account;
    return account;
  }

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
