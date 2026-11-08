import 'package:firebase_auth/firebase_auth.dart';

/// Sync was attempted without a signed-in staff account.
class CloudSignInRequired implements Exception {
  const CloudSignInRequired();

  @override
  String toString() => 'CloudSignInRequired';
}

/// Result of [FirebaseAuthSession.requireStaffUser].
class FirebaseAuthSessionResult {
  const FirebaseAuthSessionResult._({required this.isSignedIn, this.error});

  const FirebaseAuthSessionResult.ok() : this._(isSignedIn: true);

  const FirebaseAuthSessionResult.failed(Object error)
      : this._(isSignedIn: false, error: error);

  final bool isSignedIn;
  final Object? error;
}

/// Sync needs an email/password staff session (see `CloudAccountService`).
/// Anonymous sessions from older builds are signed out — rules reject them.
abstract final class FirebaseAuthSession {
  /// Does not throw — check [FirebaseAuthSessionResult.isSignedIn].
  static Future<FirebaseAuthSessionResult> requireStaffUser(
    FirebaseAuth auth,
  ) async {
    final user = auth.currentUser;
    if (user == null) {
      return const FirebaseAuthSessionResult.failed(CloudSignInRequired());
    }
    if (user.isAnonymous) {
      await auth.signOut();
      return const FirebaseAuthSessionResult.failed(CloudSignInRequired());
    }
    return const FirebaseAuthSessionResult.ok();
  }
}
