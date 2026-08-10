import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/delete_category_usecase.dart';
import '../../../domain/usecases/save_category_usecase.dart';
import 'category_save_event.dart';
import 'category_save_state.dart';

@injectable
class CategorySaveBloc extends Bloc<CategorySaveEvent, CategorySaveState> {
  CategorySaveBloc(
    this._saveCategoryUseCase,
    this._deleteCategoryUseCase,
  ) : super(const CategorySaveInitial()) {
    on<CategorySaveSubmitted>(_onSaveSubmitted);
    on<CategoryDeleteSubmitted>(_onDeleteSubmitted);
  }

  final SaveCategoryUseCase _saveCategoryUseCase;
  final DeleteCategoryUseCase _deleteCategoryUseCase;

  Future<void> _onSaveSubmitted(
    CategorySaveSubmitted event,
    Emitter<CategorySaveState> emit,
  ) async {
    emit(const CategorySaveLoading());
    final result = await _saveCategoryUseCase.execute(
      SaveCategoryParams(category: event.category),
    );
    await result.when(
      success: (_) {
        emit(const CategorySaveSuccess());
        emit(const CategorySaveInitial());
      },
      failure: (ApiException error) => emit(CategorySaveFailure(error.message)),
    );
  }

  Future<void> _onDeleteSubmitted(
    CategoryDeleteSubmitted event,
    Emitter<CategorySaveState> emit,
  ) async {
    emit(const CategorySaveLoading());
    final result = await _deleteCategoryUseCase.execute(
      DeleteCategoryParams(id: event.category.id),
    );
    await result.when(
      success: (_) {
        emit(const CategoryDeleteSuccess());
        emit(const CategorySaveInitial());
      },
      failure: (ApiException error) => emit(CategorySaveFailure(error.message)),
    );
  }
}
