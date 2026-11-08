import 'package:equatable/equatable.dart';

import '../../../domain/entities/storage_location_entity.dart';

sealed class StorageLocationSaveEvent extends Equatable {
  const StorageLocationSaveEvent();

  @override
  List<Object?> get props => [];
}

final class StorageLocationSaveSubmitted extends StorageLocationSaveEvent {
  const StorageLocationSaveSubmitted(this.location);

  final StorageLocationEntity location;

  @override
  List<Object?> get props => [location];
}

final class StorageLocationDeleteSubmitted extends StorageLocationSaveEvent {
  const StorageLocationDeleteSubmitted(this.location);

  final StorageLocationEntity location;

  @override
  List<Object?> get props => [location];
}
