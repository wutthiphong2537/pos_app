import 'package:equatable/equatable.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/product_entity.dart';

enum ProductStatusFilter { all, active, inactive }

sealed class ProductListState extends Equatable {
  const ProductListState();

  @override
  List<Object?> get props => [];
}

final class ProductListInitial extends ProductListState {
  const ProductListInitial();
}

final class ProductListReady extends ProductListState {
  const ProductListReady({
    required this.products,
    this.categories = const [],
    this.searchQuery = '',
    this.selectedCategoryId,
    this.statusFilter = ProductStatusFilter.all,
  });

  /// Sentinel for filtering products without a category (matches web `NO_CATEGORY`).
  static const noCategoryId = '__none__';

  final List<ProductEntity> products;
  final List<CategoryEntity> categories;
  final String searchQuery;
  final String? selectedCategoryId;
  final ProductStatusFilter statusFilter;

  List<ProductEntity> get visibleProducts {
    final query = searchQuery.trim().toLowerCase();

    return products
        .where((product) {
          return switch (statusFilter) {
            ProductStatusFilter.all => true,
            ProductStatusFilter.active => product.isActive,
            ProductStatusFilter.inactive => !product.isActive,
          };
        })
        .where((product) {
          if (selectedCategoryId == null) {
            return true;
          }
          if (selectedCategoryId == noCategoryId) {
            return product.categoryId == null || product.categoryId!.isEmpty;
          }
          return product.categoryId == selectedCategoryId;
        })
        .where(
          (product) =>
              query.isEmpty ||
              product.name.toLowerCase().contains(query) ||
              (product.barcode?.toLowerCase().contains(query) ?? false) ||
              (product.sku?.toLowerCase().contains(query) ?? false),
        )
        .toList();
  }

  ProductListReady copyWith({
    List<ProductEntity>? products,
    List<CategoryEntity>? categories,
    String? searchQuery,
    String? selectedCategoryId,
    bool clearCategoryFilter = false,
    ProductStatusFilter? statusFilter,
  }) {
    return ProductListReady(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: clearCategoryFilter
          ? null
          : selectedCategoryId ?? this.selectedCategoryId,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }

  @override
  List<Object?> get props => [
        products,
        categories,
        searchQuery,
        selectedCategoryId,
        statusFilter,
      ];
}

final class ProductListFailure extends ProductListState {
  const ProductListFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
