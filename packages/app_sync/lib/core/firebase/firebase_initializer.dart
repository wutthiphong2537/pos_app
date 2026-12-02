import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'pos_firebase.dart';

/// Bootstraps the default [FirebaseApp] for the running flavor.
///
/// All flavors (`dev` / `stg` / `prd`) use the **same** Firebase project
/// [PosFirebase.projectId] (`pos-app-3f0c4`) shared with `pos_web`. Native
/// per-flavor config files still differ by Android/iOS app id, but `project_id`
/// must stay `pos-app-3f0c4`.
///
/// - **Android** — `android/app/src/{dev,stg,prd}/google-services.json`
/// - **iOS** — `ios/config/{dev,stg,prd}/GoogleService-Info.plist`
///
/// [Firebase.initializeApp] (no `options`) reads the bundled flavor config.
///
/// Initialization is **best-effort**: missing config keeps the app booting with
/// Firebase features disabled. Check [isAvailable] before using Firebase.
class FirebaseInitializer {
  FirebaseInitializer._();

  static bool _isAvailable = false;

  /// Whether the default Firebase app initialized successfully this session.
  static bool get isAvailable => _isAvailable;

  /// Initializes the default Firebase app. Safe to call once during startup,
  /// before `configureDependencies`. Never throws — returns `true` on success.
  static Future<bool> initialize() async {
    if (_isAvailable || Firebase.apps.isNotEmpty) {
      _isAvailable = PosFirebase.isExpectedProject;
      if (!_isAvailable) {
        debugPrint(
          '[FirebaseInitializer] Unexpected Firebase project '
          '"${PosFirebase.currentProjectId}" — expected "${PosFirebase.projectId}".',
        );
      }
      return _isAvailable;
    }

    try {
      await Firebase.initializeApp();
      _isAvailable = PosFirebase.isExpectedProject;
      if (_isAvailable) {
        debugPrint(
          '[FirebaseInitializer] Firebase initialized '
          '(${PosFirebase.projectId}).',
        );
      } else {
        debugPrint(
          '[FirebaseInitializer] Firebase initialized but project '
          '"${PosFirebase.currentProjectId}" is not "${PosFirebase.projectId}".',
        );
      }
    } catch (error, stackTrace) {
      _isAvailable = false;
      debugPrint(
        '[FirebaseInitializer] Firebase not initialized — '
        'sync/storage features disabled until config files are added. '
        'Error: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
    }

    return _isAvailable;
  }
}
