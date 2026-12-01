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
    this.quickKeyOrder = const [],
  });

  static const lowStockThreshold = 5;

  final List<ProductEntity> products;
  final List<CategoryEntity> categories;
  final String searchQuery;
  final String? selectedCategoryId;

  /// Preferred display order of quick-key product ids (device-local).
  final List<String> quickKeyOrder;

  List<ProductEntity> get quickKeyProducts {
    final byId = {
      for (final product in products)
        if (product.isQuickKey) product.id: product,
    };
    final ordered = <ProductEntity>[];
    for (final id in quickKeyOrder) {
      final product = byId.remove(id);
      if (product != null) {
        ordered.add(product);
      }
    }
    ordered.addAll(byId.values);
    return ordered;
  }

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
  /// Quick-key products that match the filter are listed first (by [quickKeyOrder]).
  List<ProductEntity> filteredProducts({Set<String> pinnedIds = const {}}) {
    final query = searchQuery.trim().toLowerCase();
    final filtered = products.where((product) {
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

    final orderIndex = <String, int>{
      for (var i = 0; i < quickKeyOrder.length; i++) quickKeyOrder[i]: i,
    };
    final quickKeys = <ProductEntity>[];
    final rest = <ProductEntity>[];
    for (final product in filtered) {
      if (product.isQuickKey) {
        quickKeys.add(product);
      } else {
        rest.add(product);
      }
    }
    quickKeys.sort((a, b) {
      final ai = orderIndex[a.id] ?? 1 << 20;
      final bi = orderIndex[b.id] ?? 1 << 20;
      final byOrder = ai.compareTo(bi);
      if (byOrder != 0) {
        return byOrder;
      }
      return a.name.compareTo(b.name);
    });
    return [...quickKeys, ...rest];
  }

  SalesCatalogReady copyWith({
    List<ProductEntity>? products,
    List<CategoryEntity>? categories,
    String? searchQuery,
    String? selectedCategoryId,
    List<String>? quickKeyOrder,
  }) {
    return SalesCatalogReady(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      quickKeyOrder: quickKeyOrder ?? this.quickKeyOrder,
    );
  }

  @override
  List<Object?> get props => [
        products,
        categories,
        searchQuery,
        selectedCategoryId,
        quickKeyOrder,
      ];
}

final class SalesCatalogFailure extends SalesCatalogState {
  const SalesCatalogFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
