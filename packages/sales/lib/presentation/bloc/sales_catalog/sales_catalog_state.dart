import 'package:equatable/equatable.dart';
import 'package:products/products.dart';

sealed class SalesCatalogState extends Equatable {
  const SalesCatalogState();

  @override
  List<Object?> get props => [];
}

final class SalesCatalogInitial extends SalesCatalogState {
  const SalesCatalogInitial();
}

final class SalesCatalogReady extends SalesCatalogState {
  const SalesCatalogReady({
    required this.products,
    required this.categories,
    this.searchQuery = '',
    this.selectedCategoryId,
  });

  static const lowStockThreshold = 5;

  final List<ProductEntity> products;
  final List<CategoryEntity> categories;
  final String searchQuery;
  final String? selectedCategoryId;

  List<ProductEntity> get quickKeyProducts => products
      .where((product) => product.isQuickKey)
      .take(12)
      .toList();

  List<ProductEntity> get lowStockProducts {
    return products
        .where(
          (product) => product.isActive && product.stock <= lowStockThreshold,
        )
        .toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));
  }

  /// [pinnedIds] stay visible even when the search query would filter them out
  /// (e.g. products already in the cart while a barcode is being typed).
  List<ProductEntity> filteredProducts({Set<String> pinnedIds = const {}}) {
    final query = searchQuery.trim().toLowerCase();
    return products.where((product) {
      if (pinnedIds.contains(product.id)) {
        return true;
      }
      final matchesCategory = selectedCategoryId == null ||
          product.categoryId == selectedCategoryId;
      if (!matchesCategory) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }

      return product.name.toLowerCase().contains(query) ||
          (product.barcode?.toLowerCase().contains(query) ?? false) ||
          (product.sku?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  SalesCatalogReady copyWith({
    List<ProductEntity>? products,
    List<CategoryEntity>? categories,
    String? searchQuery,
    String? selectedCategoryId,
  }) {
    return SalesCatalogReady(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
    );
  }

  @override
  List<Object?> get props => [
        products,
        categories,
        searchQuery,
        selectedCategoryId,
      ];
}

final class SalesCatalogFailure extends SalesCatalogState {
  const SalesCatalogFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
