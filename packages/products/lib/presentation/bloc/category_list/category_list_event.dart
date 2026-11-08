import 'package:equatable/equatable.dart';

import '../../../domain/entities/category_entity.dart';

sealed class CategoryListEvent extends Equatable {
  const CategoryListEvent();

  @override
  List<Object?> get props => [];
}

final class CategoryListStarted extends CategoryListEvent {
  const CategoryListStarted();
}

final class CategoryListSearchChanged extends CategoryListEvent {
  const CategoryListSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class CategoryListDataReceived extends CategoryListEvent {
  const CategoryListDataReceived(this.categories);

  final List<CategoryEntity> categories;

  @override
  List<Object?> get props => [categories];
}

final class CategoryListStreamFailed extends CategoryListEvent {
  const CategoryListStreamFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class CategoryMoveSubmitted extends CategoryListEvent {
  const CategoryMoveSubmitted({
    required this.categoryId,
    required this.up,
  });

  final String categoryId;
  final bool up;

  @override
  List<Object?> get props => [categoryId, up];
}
