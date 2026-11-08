import 'package:equatable/equatable.dart';

sealed class LocationProductsEvent extends Equatable {
  const LocationProductsEvent();

  @override
  List<Object?> get props => [];
}

class LocationProductsStarted extends LocationProductsEvent {
  const LocationProductsStarted(this.locationId);

  final String locationId;

  @override
  List<Object?> get props => [locationId];
}

class LocationProductsScanSubmitted extends LocationProductsEvent {
  const LocationProductsScanSubmitted(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

class LocationProductsRemoveRequested extends LocationProductsEvent {
  const LocationProductsRemoveRequested(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}
