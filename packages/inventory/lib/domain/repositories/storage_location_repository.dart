import '../entities/storage_location_entity.dart';

abstract interface class StorageLocationRepository {
  Stream<List<StorageLocationEntity>> watchLocations();

  Future<List<StorageLocationEntity>> getActiveLocations();

  Future<List<StorageLocationEntity>> getLocations();

  Future<StorageLocationEntity?> getLocationById(String id);

  Future<void> saveLocation(StorageLocationEntity location);

  Future<void> deleteLocation(String id);
}
