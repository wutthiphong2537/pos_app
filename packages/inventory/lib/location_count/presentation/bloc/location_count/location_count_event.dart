import 'package:equatable/equatable.dart';

sealed class LocationCountEvent extends Equatable {
  const LocationCountEvent();

  @override
  List<Object?> get props => [];
}

class LocationCountStarted extends LocationCountEvent {
  const LocationCountStarted(this.locationId);

  final String locationId;

  @override
  List<Object?> get props => [locationId];
}

class LocationCountScanSubmitted extends LocationCountEvent {
  const LocationCountScanSubmitted(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

class LocationCountItemManualEdit extends LocationCountEvent {
  const LocationCountItemManualEdit({
    required this.productId,
    required this.countedQty,
  });

  final String productId;
  final int countedQty;

  @override
  List<Object?> get props => [productId, countedQty];
}

class LocationCountSubmitRequested extends LocationCountEvent {
  const LocationCountSubmitRequested();
}
