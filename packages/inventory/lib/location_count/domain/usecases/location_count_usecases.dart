import 'package:injectable/injectable.dart';

import '../entities/location_count_session_entity.dart';
import '../repositories/location_count_repository.dart';

abstract final class LocationScanPrefix {
  static const posLoc = 'POSLOC:';
}

@injectable
class ParseLocationScanUseCase {
  String? call(String scanValue) {
    final trimmed = scanValue.trim();
    if (!trimmed.startsWith(LocationScanPrefix.posLoc)) {
      return null;
    }

    final locationId = trimmed.substring(LocationScanPrefix.posLoc.length).trim();
    return locationId.isEmpty ? null : locationId;
  }
}

@injectable
class GetProductsAtLocationUseCase {
  GetProductsAtLocationUseCase(this._repository);

  final LocationCountRepository _repository;

  Future<LocationCountSessionEntity?> call(String locationId) =>
      _repository.loadSession(locationId);
}

class SubmitLocationCountParams {
  const SubmitLocationCountParams({
    required this.session,
    required this.note,
  });

  final LocationCountSessionEntity session;
  final String note;
}

@injectable
class SubmitLocationCountUseCase {
  SubmitLocationCountUseCase(this._repository);

  final LocationCountRepository _repository;

  Future<void> call(SubmitLocationCountParams params) =>
      _repository.submitCount(
        session: params.session,
        note: params.note,
      );
}
