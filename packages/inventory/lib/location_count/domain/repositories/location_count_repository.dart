import '../entities/location_count_session_entity.dart';

abstract interface class LocationCountRepository {
  Future<LocationCountSessionEntity?> loadSession(String locationId);

  Future<void> submitCount({
    required LocationCountSessionEntity session,
    required String note,
  });
}
