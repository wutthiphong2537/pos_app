import 'package:equatable/equatable.dart';

import '../../../domain/entities/category_entity.dart';

sealed class CategoryListState extends Equatable {
  const CategoryListState();

  @override
  List<Object?> get props => [];
}

final class CategoryListInitial extends CategoryListState {
  const CategoryListInitial();
}

final class CategoryListReady extends CategoryListState {
  const CategoryListReady({
    required this.categories,
    this.searchQuery = '',
  });

  final List<CategoryEntity> categories;
  final String searchQuery;

  List<CategoryEntity> get visibleCategories {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return categories;
    }

    return categories
        .where((category) => category.name.toLowerCase().contains(query))
        .toList();
  }

  CategoryListReady copyWith({
    List<CategoryEntity>? categories,
    String? searchQuery,
  }) {
    return CategoryListReady(
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [categories, searchQuery];
}

final class CategoryListFailure extends CategoryListState {
  const CategoryListFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
