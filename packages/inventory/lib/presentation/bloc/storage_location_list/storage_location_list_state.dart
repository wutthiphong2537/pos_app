import 'package:equatable/equatable.dart';

import '../../../domain/entities/storage_location_entity.dart';

sealed class StorageLocationListState extends Equatable {
  const StorageLocationListState();

  @override
  List<Object?> get props => [];
}

final class StorageLocationListInitial extends StorageLocationListState {
  const StorageLocationListInitial();
}

final class StorageLocationListReady extends StorageLocationListState {
  const StorageLocationListReady({
    required this.locations,
    this.searchQuery = '',
  });

  final List<StorageLocationEntity> locations;
  final String searchQuery;

  List<StorageLocationEntity> get filteredLocations {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return locations;
    }
    return locations
        .where(
          (location) =>
              location.code.toLowerCase().contains(query) ||
              location.name.toLowerCase().contains(query) ||
              (location.zone?.toLowerCase().contains(query) ?? false),
        )
        .toList();
  }

  StorageLocationListReady copyWith({
    List<StorageLocationEntity>? locations,
    String? searchQuery,
  }) =>
      StorageLocationListReady(
        locations: locations ?? this.locations,
        searchQuery: searchQuery ?? this.searchQuery,
      );

  @override
  List<Object?> get props => [locations, searchQuery];
}

final class StorageLocationListFailure extends StorageLocationListState {
  const StorageLocationListFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
