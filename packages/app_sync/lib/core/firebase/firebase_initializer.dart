import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Bootstraps the default [FirebaseApp] for the running flavor.
///
/// ## Why no `firebase_options.dart`?
///
/// This app ships three flavors (`dev` / `stg` / `prd`) that map to separate
/// Firebase projects. Instead of a single generated `DefaultFirebaseOptions`,
/// we rely on the **native per-flavor config files** so the correct project is
/// selected automatically at build time:
///
/// - **Android** — place each flavor's `google-services.json` under
///   `android/app/src/{dev,stg,prd}/google-services.json` and apply the
///   `com.google.gms.google-services` Gradle plugin (see manual setup below).
/// - **iOS** — place each flavor's `GoogleService-Info.plist` under
///   `ios/config/{dev,stg,prd}/`; a "Copy Firebase config" build phase bundles
///   the one matching the active scheme (see `docs/firebase-ios.md`).
///
/// With those files in place, [Firebase.initializeApp] (no `options`) reads the
/// bundled configuration for the active flavor.
///
/// ## Manual developer setup (run once per environment)
///
/// 1. Install the CLI: `dart pub global activate flutterfire_cli`.
/// 2. Create/link the Firebase projects (e.g. `pos-dev`, `pos-stg`, `pos-prd`).
/// 3. For each flavor, register the app ids from the root `flavorizr` block:
///    - dev → `com.dohome.pos.dev`
///    - stg → `com.dohome.pos.stg`
///    - prd → `com.dohome.pos`
///    and download the platform config files into the locations above.
///    (`flutterfire configure --project=<id> --out=... ` can generate them.)
/// 4. Android: apply the google-services Gradle plugin. iOS: drop each plist in
///    `ios/config/<flavor>/` (podfile is already pinned to `15.0`).
///
/// ## Resilience
///
/// Initialization is **best-effort**: if the config files are not present yet
/// (e.g. a fresh checkout before setup), the app still boots and Firebase-backed
/// features stay disabled instead of crashing. Check [isAvailable] before using
/// any injected Firebase instance.
class FirebaseInitializer {
  FirebaseInitializer._();

  static bool _isAvailable = false;

  /// Whether the default Firebase app initialized successfully this session.
  static bool get isAvailable => _isAvailable;

  /// Initializes the default Firebase app. Safe to call once during startup,
  /// before `configureDependencies`. Never throws — returns `true` on success.
  static Future<bool> initialize() async {
    if (_isAvailable || Firebase.apps.isNotEmpty) {
      _isAvailable = true;
      return true;
    }

    try {
      await Firebase.initializeApp();
      _isAvailable = true;
      debugPrint('[FirebaseInitializer] Firebase initialized.');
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
