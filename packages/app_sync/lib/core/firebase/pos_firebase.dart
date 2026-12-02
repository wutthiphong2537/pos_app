import 'package:firebase_core/firebase_core.dart';

/// Canonical Firebase project for this POS tablet + web back office.
abstract final class PosFirebase {
  static const projectId = 'pos-app-3f0c4';

  /// Active default app project id, or `null` when Firebase is not initialized.
  static String? get currentProjectId {
    if (Firebase.apps.isEmpty) {
      return null;
    }
    return Firebase.app().options.projectId;
  }

  /// Whether the running app is wired to [projectId].
  static bool get isExpectedProject => currentProjectId == projectId;
}
