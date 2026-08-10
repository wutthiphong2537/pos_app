import 'package:equatable/equatable.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/product_entity.dart';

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
    this.showInactive = false,
  });

  final List<ProductEntity> products;
  final List<CategoryEntity> categories;
  final String searchQuery;
  final String? selectedCategoryId;
  final bool showInactive;

  List<ProductEntity> get visibleProducts {
    final query = searchQuery.trim().toLowerCase();

    return products
        .where((product) => showInactive || product.isActive)
        .where(
          (product) =>
              selectedCategoryId == null ||
              product.categoryId == selectedCategoryId,
        )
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
    bool? showInactive,
  }) {
    return ProductListReady(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: clearCategoryFilter
          ? null
          : selectedCategoryId ?? this.selectedCategoryId,
      showInactive: showInactive ?? this.showInactive,
    );
  }

  @override
  List<Object?> get props => [
        products,
        categories,
        searchQuery,
        selectedCategoryId,
        showInactive,
      ];
}

final class ProductListFailure extends ProductListState {
  const ProductListFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
