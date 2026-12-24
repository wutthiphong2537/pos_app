import '../entities/print_document_kind.dart';
import '../entities/print_profile.dart';
import '../entities/receipt_layout.dart';

abstract interface class PrintProfileRepository {
  Future<List<PrintProfile>> listProfiles(PrintDocumentKind kind);

  Future<PrintProfile> getActiveProfile(PrintDocumentKind kind);

  Future<ReceiptLayout> getActiveReceiptLayout();

  Future<ReceiptLayout> getActiveMoneyServiceReceiptLayout();

  Future<ReceiptLayout> getActiveTransferReceiptLayout();

  Future<PrintProfile> saveProfile(PrintProfile profile);

  /// Apply layout from Firestore without marking the profile pending.
  Future<PrintProfile> applyRemoteReceiptLayout({
    required ReceiptLayout layout,
    required DateTime updatedAt,
    String? profileName,
  });

  Future<PrintProfile> applyRemoteMoneyServiceReceiptLayout({
    required ReceiptLayout layout,
    required DateTime updatedAt,
    String? profileName,
  });

  Future<PrintProfile> applyRemoteTransferReceiptLayout({
    required ReceiptLayout layout,
    required DateTime updatedAt,
    String? profileName,
  });

  Future<PrintProfile> markReceiptSettingsSynced(String profileId);

  Future<void> setActive({
    required PrintDocumentKind kind,
    required String profileId,
  });

  Future<void> deleteProfile({
    required PrintDocumentKind kind,
    required String profileId,
  });
}
