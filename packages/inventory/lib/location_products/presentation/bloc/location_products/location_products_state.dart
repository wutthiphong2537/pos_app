import 'package:equatable/equatable.dart';

import '../../../domain/entities/location_assigned_product_entity.dart';

sealed class LocationProductsState extends Equatable {
  const LocationProductsState();

  @override
  List<Object?> get props => [];
}

class LocationProductsInitial extends LocationProductsState {
  const LocationProductsInitial();
}

class LocationProductsLoading extends LocationProductsState {
  const LocationProductsLoading();
}

class LocationProductsReady extends LocationProductsState {
  const LocationProductsReady({
    required this.locationId,
    required this.locationLabel,
    required this.products,
    this.isBusy = false,
    this.message,
  });

  final String locationId;
  final String locationLabel;
  final List<LocationAssignedProductEntity> products;
  final bool isBusy;
  final String? message;

  LocationProductsReady copyWith({
    String? locationLabel,
    List<LocationAssignedProductEntity>? products,
    bool? isBusy,
    String? message,
    bool clearMessage = false,
  }) =>
      LocationProductsReady(
        locationId: locationId,
        locationLabel: locationLabel ?? this.locationLabel,
        products: products ?? this.products,
        isBusy: isBusy ?? this.isBusy,
        message: clearMessage ? null : message ?? this.message,
      );

  @override
  List<Object?> get props => [
        locationId,
        locationLabel,
        products,
        isBusy,
        message,
      ];
}

class LocationProductsFailure extends LocationProductsState {
  const LocationProductsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
