import 'package:equatable/equatable.dart';
import 'package:products/products.dart';

sealed class SalesCatalogEvent extends Equatable {
  const SalesCatalogEvent();

  @override
  List<Object?> get props => [];
}

final class SalesCatalogStarted extends SalesCatalogEvent {
  const SalesCatalogStarted();
}

final class SalesCatalogDataReceived extends SalesCatalogEvent {
  const SalesCatalogDataReceived(this.products);

  final List<ProductEntity> products;

  @override
  List<Object?> get props => [products];
}

final class SalesCatalogSearchChanged extends SalesCatalogEvent {
  const SalesCatalogSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class SalesCatalogCategoryChanged extends SalesCatalogEvent {
  const SalesCatalogCategoryChanged(this.categoryId);

  final String? categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class SalesCatalogQuickKeyOrderUpdated extends SalesCatalogEvent {
  const SalesCatalogQuickKeyOrderUpdated(this.quickKeyOrder);

  final List<String> quickKeyOrder;

  @override
  List<Object?> get props => [quickKeyOrder];
}

final class SalesCatalogStreamFailed extends SalesCatalogEvent {
  const SalesCatalogStreamFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
