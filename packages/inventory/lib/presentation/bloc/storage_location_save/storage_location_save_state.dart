import 'package:equatable/equatable.dart';

sealed class StorageLocationSaveState extends Equatable {
  const StorageLocationSaveState();

  @override
  List<Object?> get props => [];
}

final class StorageLocationSaveInitial extends StorageLocationSaveState {
  const StorageLocationSaveInitial();
}

final class StorageLocationSaveLoading extends StorageLocationSaveState {
  const StorageLocationSaveLoading();
}

final class StorageLocationSaveSuccess extends StorageLocationSaveState {
  const StorageLocationSaveSuccess();
}

final class StorageLocationDeleteSuccess extends StorageLocationSaveState {
  const StorageLocationDeleteSuccess();
}

final class StorageLocationSaveFailure extends StorageLocationSaveState {
  const StorageLocationSaveFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
