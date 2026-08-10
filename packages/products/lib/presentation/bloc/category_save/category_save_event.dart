import 'package:equatable/equatable.dart';

import '../../../domain/entities/category_entity.dart';

sealed class CategorySaveEvent extends Equatable {
  const CategorySaveEvent();

  @override
  List<Object?> get props => [];
}

final class CategorySaveSubmitted extends CategorySaveEvent {
  const CategorySaveSubmitted(this.category);

  final CategoryEntity category;

  @override
  List<Object?> get props => [category];
}

final class CategoryDeleteSubmitted extends CategorySaveEvent {
  const CategoryDeleteSubmitted(this.category);

  final CategoryEntity category;

  @override
  List<Object?> get props => [category];
}
