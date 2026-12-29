import 'package:equatable/equatable.dart';

import 'product_form_state.dart';

sealed class ProductFormEvent extends Equatable {
  const ProductFormEvent();

  @override
  List<Object?> get props => [];
}

final class ProductFormInitialized extends ProductFormEvent {
  const ProductFormInitialized({this.productId});

  final String? productId;

  @override
  List<Object?> get props => [productId];
}

final class ProductFormNameChanged extends ProductFormEvent {
  const ProductFormNameChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class ProductFormBarcodeChanged extends ProductFormEvent {
  const ProductFormBarcodeChanged(this.barcode);

  final String barcode;

  @override
  List<Object?> get props => [barcode];
}

final class ProductFormSkuChanged extends ProductFormEvent {
  const ProductFormSkuChanged(this.sku);

  final String sku;

  @override
  List<Object?> get props => [sku];
}

final class ProductFormCategoryChanged extends ProductFormEvent {
  const ProductFormCategoryChanged(this.categoryId);

  final String? categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class ProductFormUnitChanged extends ProductFormEvent {
  const ProductFormUnitChanged(this.unit);

  final String unit;

  @override
  List<Object?> get props => [unit];
}

final class ProductFormPriceChanged extends ProductFormEvent {
  const ProductFormPriceChanged(this.price);

  final String price;

  @override
  List<Object?> get props => [price];
}

final class ProductFormCostChanged extends ProductFormEvent {
  const ProductFormCostChanged(this.cost);

  final String cost;

  @override
  List<Object?> get props => [cost];
}

final class ProductFormStockChanged extends ProductFormEvent {
  const ProductFormStockChanged(this.stock);

  final String stock;

  @override
  List<Object?> get props => [stock];
}

final class ProductFormImagePicked extends ProductFormEvent {
  const ProductFormImagePicked(this.path);

  final String path;

  @override
  List<Object?> get props => [path];
}

final class ProductFormImageRemoved extends ProductFormEvent {
  const ProductFormImageRemoved();
}

final class ProductFormQuickKeyChanged extends ProductFormEvent {
  const ProductFormQuickKeyChanged(this.isQuickKey);

  final bool isQuickKey;

  @override
  List<Object?> get props => [isQuickKey];
}

final class ProductFormEarnsPointsChanged extends ProductFormEvent {
  const ProductFormEarnsPointsChanged(this.earnsPoints);

  final bool earnsPoints;

  @override
  List<Object?> get props => [earnsPoints];
}

final class ProductFormTracksExpiryChanged extends ProductFormEvent {
  const ProductFormTracksExpiryChanged(this.tracksExpiry);

  final bool tracksExpiry;

  @override
  List<Object?> get props => [tracksExpiry];
}

final class ProductFormExpiryAlertDaysChanged extends ProductFormEvent {
  const ProductFormExpiryAlertDaysChanged(this.days);

  final String days;

  @override
  List<Object?> get props => [days];
}

final class ProductFormDefaultShelfLifeDaysChanged extends ProductFormEvent {
  const ProductFormDefaultShelfLifeDaysChanged(this.days);

  final String days;

  @override
  List<Object?> get props => [days];
}

final class ProductFormPrimaryLocationChanged extends ProductFormEvent {
  const ProductFormPrimaryLocationChanged(this.locationId);

  final String? locationId;

  @override
  List<Object?> get props => [locationId];
}

final class ProductFormAllowedLocationToggled extends ProductFormEvent {
  const ProductFormAllowedLocationToggled(this.locationId);

  final String locationId;

  @override
  List<Object?> get props => [locationId];
}

final class ProductFormValidationFailed extends ProductFormEvent {
  const ProductFormValidationFailed(this.error);

  final ProductFormFieldError error;

  @override
  List<Object?> get props => [error];
}

final class ProductFormLoadFailed extends ProductFormEvent {
  const ProductFormLoadFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
