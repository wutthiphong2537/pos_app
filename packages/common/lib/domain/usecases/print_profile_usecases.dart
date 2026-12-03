import 'package:injectable/injectable.dart';

import '../entities/price_tag_layout.dart';
import '../entities/print_document_kind.dart';
import '../entities/print_profile.dart';
import '../entities/receipt_layout.dart';
import '../entities/shelf_tag_layout.dart';
import '../repositories/print_profile_repository.dart';

@injectable
class ListPrintProfilesUseCase {
  ListPrintProfilesUseCase(this._repository);

  final PrintProfileRepository _repository;

  Future<List<PrintProfile>> call(PrintDocumentKind kind) =>
      _repository.listProfiles(kind);
}

@injectable
class GetActivePrintProfileUseCase {
  GetActivePrintProfileUseCase(this._repository);

  final PrintProfileRepository _repository;

  Future<PrintProfile> call(PrintDocumentKind kind) =>
      _repository.getActiveProfile(kind);
}

@injectable
class GetActiveReceiptLayoutUseCase {
  GetActiveReceiptLayoutUseCase(this._repository);

  final PrintProfileRepository _repository;

  Future<ReceiptLayout> call() => _repository.getActiveReceiptLayout();
}

@injectable
class SavePrintProfileUseCase {
  SavePrintProfileUseCase(this._repository);

  final PrintProfileRepository _repository;

  Future<PrintProfile> call(PrintProfile profile) =>
      _repository.saveProfile(profile);
}

@injectable
class SetActivePrintProfileUseCase {
  SetActivePrintProfileUseCase(this._repository);

  final PrintProfileRepository _repository;

  Future<void> call({
    required PrintDocumentKind kind,
    required String profileId,
  }) =>
      _repository.setActive(kind: kind, profileId: profileId);
}

@injectable
class DeletePrintProfileUseCase {
  DeletePrintProfileUseCase(this._repository);

  final PrintProfileRepository _repository;

  Future<void> call({
    required PrintDocumentKind kind,
    required String profileId,
  }) =>
      _repository.deleteProfile(kind: kind, profileId: profileId);
}

@injectable
class CreatePrintProfileUseCase {
  CreatePrintProfileUseCase(this._repository);

  final PrintProfileRepository _repository;

  Future<PrintProfile> call({
    required PrintDocumentKind kind,
    required String name,
  }) {
    final profile = PrintProfile(
      id: '${kind.name}_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'โปรไฟล์ใหม่' : name.trim(),
      kind: kind,
      isActive: false,
      updatedAt: DateTime.now().toUtc(),
      receiptLayout:
          kind == PrintDocumentKind.receipt ? ReceiptLayout.defaults() : null,
      priceTagLayout:
          kind == PrintDocumentKind.priceTag ? PriceTagLayout.defaults() : null,
      shelfTagLayout:
          kind == PrintDocumentKind.shelfTag ? ShelfTagLayout.defaults() : null,
    );
    return _repository.saveProfile(profile);
  }
}
