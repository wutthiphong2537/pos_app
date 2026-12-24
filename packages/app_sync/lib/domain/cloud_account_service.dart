import 'entities/cloud_account.dart';

/// Firebase email/password session for the tablet and for sync.
abstract interface class CloudAccountService {
  CloudAccount? get currentAccount;

  Stream<CloudAccount?> get accountStream;

  /// Waits until persisted auth state is known, then returns the account.
  Future<CloudAccount?> restoreSession();

  /// Only active managers (`users/{uid}`) are accepted; throws
  /// [CloudAccountException] otherwise.
  Future<CloudAccount> signIn({
    required String email,
    required String password,
  });

  /// Verifies a manager password without replacing the current cashier session.
  Future<CloudAccount> verifyManagerCredentials({
    required String email,
    required String password,
  });

  Future<void> signOut();
}
