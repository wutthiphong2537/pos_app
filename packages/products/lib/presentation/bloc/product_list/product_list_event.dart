import 'package:equatable/equatable.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/product_entity.dart';
import 'product_list_state.dart';

sealed class ProductListEvent extends Equatable {
  const ProductListEvent();

  @override
  List<Object?> get props => [];
}

final class ProductListStarted extends ProductListEvent {
  const ProductListStarted();
}

final class ProductListSearchChanged extends ProductListEvent {
  const ProductListSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ProductListCategoryChanged extends ProductListEvent {
  const ProductListCategoryChanged(this.categoryId);

  final String? categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class ProductListStatusFilterChanged extends ProductListEvent {
  const ProductListStatusFilterChanged(this.statusFilter);

  final ProductStatusFilter statusFilter;

  @override
  List<Object?> get props => [statusFilter];
}

final class ProductListCategoriesReceived extends ProductListEvent {
  const ProductListCategoriesReceived(this.categories);

  final List<CategoryEntity> categories;

  @override
  List<Object?> get props => [categories];
}

final class ProductListDataReceived extends ProductListEvent {
  const ProductListDataReceived(this.products);

  final List<ProductEntity> products;

  @override
  List<Object?> get props => [products];
}

final class ProductListStreamFailed extends ProductListEvent {
  const ProductListStreamFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
