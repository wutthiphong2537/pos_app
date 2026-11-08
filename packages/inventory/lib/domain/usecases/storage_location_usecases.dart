import 'package:injectable/injectable.dart';

import '../entities/storage_location_entity.dart';
import '../repositories/storage_location_repository.dart';

@injectable
class WatchStorageLocationsUseCase {
  WatchStorageLocationsUseCase(this._repository);

  final StorageLocationRepository _repository;

  Stream<List<StorageLocationEntity>> call() => _repository.watchLocations();
}

@injectable
class GetActiveStorageLocationsUseCase {
  GetActiveStorageLocationsUseCase(this._repository);

  final StorageLocationRepository _repository;

  Future<List<StorageLocationEntity>> call() => _repository.getActiveLocations();
}

class SaveStorageLocationParams {
  const SaveStorageLocationParams({required this.location});

  final StorageLocationEntity location;
}

@injectable
class SaveStorageLocationUseCase {
  SaveStorageLocationUseCase(this._repository);

  final StorageLocationRepository _repository;

  Future<void> call(SaveStorageLocationParams params) =>
      _repository.saveLocation(params.location);
}

class DeleteStorageLocationParams {
  const DeleteStorageLocationParams({required this.id});

  final String id;
}

@injectable
class DeleteStorageLocationUseCase {
  DeleteStorageLocationUseCase(this._repository);

  final StorageLocationRepository _repository;

  Future<void> call(DeleteStorageLocationParams params) =>
      _repository.deleteLocation(params.id);
}
