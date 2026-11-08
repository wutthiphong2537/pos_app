import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/usecases/move_category_usecase.dart';
import '../../../domain/usecases/watch_categories_usecase.dart';
import 'category_list_event.dart';
import 'category_list_state.dart';

@injectable
class CategoryListBloc extends Bloc<CategoryListEvent, CategoryListState> {
  CategoryListBloc(
    this._watchCategoriesUseCase,
    this._moveCategoryUseCase,
  ) : super(const CategoryListInitial()) {
    on<CategoryListStarted>(_onStarted);
    on<CategoryListSearchChanged>(_onSearchChanged);
    on<CategoryListDataReceived>(_onDataReceived);
    on<CategoryListStreamFailed>(_onStreamFailed);
    on<CategoryMoveSubmitted>(_onMoveSubmitted);
  }

  final WatchCategoriesUseCase _watchCategoriesUseCase;
  final MoveCategoryUseCase _moveCategoryUseCase;
  StreamSubscription<List<CategoryEntity>>? _subscription;

  Future<void> _onStarted(
    CategoryListStarted event,
    Emitter<CategoryListState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = _watchCategoriesUseCase().listen(
      (categories) => add(CategoryListDataReceived(categories)),
      onError: (Object error) =>
          add(CategoryListStreamFailed(error.toString())),
    );
  }

  void _onSearchChanged(
    CategoryListSearchChanged event,
    Emitter<CategoryListState> emit,
  ) {
    final current = state;
    if (current is CategoryListReady) {
      emit(current.copyWith(searchQuery: event.query));
    }
  }

  void _onDataReceived(
    CategoryListDataReceived event,
    Emitter<CategoryListState> emit,
  ) {
    final current = state;
    final searchQuery = current is CategoryListReady ? current.searchQuery : '';
    emit(
      CategoryListReady(
        categories: event.categories,
        searchQuery: searchQuery,
      ),
    );
  }

  void _onStreamFailed(
    CategoryListStreamFailed event,
    Emitter<CategoryListState> emit,
  ) {
    emit(CategoryListFailure(event.message));
  }

  Future<void> _onMoveSubmitted(
    CategoryMoveSubmitted event,
    Emitter<CategoryListState> emit,
  ) async {
    await _moveCategoryUseCase.execute(
      MoveCategoryParams(categoryId: event.categoryId, up: event.up),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
