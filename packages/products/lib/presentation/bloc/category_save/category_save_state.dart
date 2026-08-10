import 'package:equatable/equatable.dart';

sealed class CategorySaveState extends Equatable {
  const CategorySaveState();

  @override
  List<Object?> get props => [];
}

final class CategorySaveInitial extends CategorySaveState {
  const CategorySaveInitial();
}

final class CategorySaveLoading extends CategorySaveState {
  const CategorySaveLoading();
}

final class CategorySaveSuccess extends CategorySaveState {
  const CategorySaveSuccess();
}

final class CategoryDeleteSuccess extends CategorySaveState {
  const CategoryDeleteSuccess();
}

final class CategorySaveFailure extends CategorySaveState {
  const CategorySaveFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
