import 'package:equatable/equatable.dart';

import '../../../domain/entities/storage_location_entity.dart';

sealed class StorageLocationListEvent extends Equatable {
  const StorageLocationListEvent();

  @override
  List<Object?> get props => [];
}

final class StorageLocationListStarted extends StorageLocationListEvent {
  const StorageLocationListStarted();
}

final class StorageLocationListDataReceived extends StorageLocationListEvent {
  const StorageLocationListDataReceived(this.locations);

  final List<StorageLocationEntity> locations;

  @override
  List<Object?> get props => [locations];
}

final class StorageLocationListStreamFailed extends StorageLocationListEvent {
  const StorageLocationListStreamFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class StorageLocationListSearchChanged extends StorageLocationListEvent {
  const StorageLocationListSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
