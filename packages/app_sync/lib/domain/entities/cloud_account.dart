import 'package:common/common.dart';

/// Firebase account used for tablet login and sync (`users/{uid}`).
class CloudAccount {
  const CloudAccount({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String uid;
  final String email;
  final String displayName;
  final StaffRole role;
}

/// Sign-in failure with a message ready to show in Thai.
class CloudAccountException implements Exception {
  const CloudAccountException(this.message);

  final String message;

  @override
  String toString() => message;
}
