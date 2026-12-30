import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/shelf_label_print.dart';
import '../../../domain/usecases/shelf_label_print_usecases.dart';
import 'shelf_label_print_event.dart';
import 'shelf_label_print_state.dart';

@injectable
class ShelfLabelPrintBloc
    extends Bloc<ShelfLabelPrintEvent, ShelfLabelPrintState> {
  ShelfLabelPrintBloc(this._load, this._print)
    : super(const ShelfLabelPrintLoading()) {
    on<ShelfLabelPrintStarted>(_onStarted);
    on<ShelfLabelProfileSelected>(
      (e, emit) => _update(emit, (s) => s.copyWith(profileId: e.profileId)),
    );
    on<ShelfLabelSearchChanged>(
      (e, emit) => _update(emit, (s) => s.copyWith(query: e.query)),
    );
    on<ShelfLabelSelectedOnlyToggled>(
      (e, emit) =>
          _update(emit, (s) => s.copyWith(selectedOnly: !s.selectedOnly)),
    );
    on<ShelfLabelPreviewed>(
      (e, emit) => _update(emit, (s) => s.copyWith(previewId: e.productId)),
    );
    on<ShelfLabelCopiesChanged>(
      (e, emit) => _update(emit, (s) {
        final next = {...s.copies};
        _set(next, e.productId, e.copies);
        return s.copyWith(copies: next, previewId: e.productId);
      }),
    );
    on<ShelfLabelBulkCopiesChanged>(
      (e, emit) => _update(emit, (s) {
        final next = {...s.copies};
        for (final p in s.visible) {
          _set(next, p.id, e.copies);
        }
        return s.copyWith(copies: next);
      }),
    );
    on<ShelfLabelPrintSubmitted>(_onSubmitted);
  }

  final LoadShelfLabelPrintContextUseCase _load;
  final PrintShelfLabelsUseCase _print;

  void _set(Map<String, int> copies, String id, int value) {
    if (value <= 0) {
      copies.remove(id);
    } else {
      copies[id] = value.clamp(1, shelfLabelMaxCopies);
    }
  }

  void _update(
    Emitter<ShelfLabelPrintState> emit,
    ShelfLabelPrintReady Function(ShelfLabelPrintReady) change,
  ) {
    final current = state;
    if (current is ShelfLabelPrintReady && !current.busy) {
      emit(change(current));
    }
  }

  String _message(Object error) =>
      error is StateError ? error.message : error.toString();

  Future<void> _onStarted(
    ShelfLabelPrintStarted event,
    Emitter<ShelfLabelPrintState> emit,
  ) async {
    try {
      final context = await _load();
      emit(
        ShelfLabelPrintReady(
          context: context,
          products: event.products,
          profileId: context.settings.active.id,
          query: event.query,
          copies: event.products.length == 1
              ? {event.products.first.id: 1}
              : const {},
        ),
      );
    } on Object catch (error) {
      emit(ShelfLabelPrintFailure('โหลดแบบป้ายไม่สำเร็จ: ${_message(error)}'));
    }
  }

  Future<void> _onSubmitted(
    ShelfLabelPrintSubmitted event,
    Emitter<ShelfLabelPrintState> emit,
  ) async {
    final current = state;
    if (current is! ShelfLabelPrintReady || current.busy) return;
    emit(current.copyWith(busy: true));
    final layout = current.profile.layout;
    try {
      await _print(
        layout: layout,
        output: event.output,
        items: [
          for (final p in current.products)
            if (current.copiesOf(p.id) > 0)
              ShelfLabelPrintItem(
                current.context.dataFor(p, layout),
                current.copiesOf(p.id),
              ),
        ],
      );
      emit(current.copyWith(busy: false));
    } on Object catch (error) {
      emit(
        current.copyWith(
          busy: false,
          error: 'พิมพ์ป้ายไม่สำเร็จ: ${_message(error)}',
        ),
      );
    }
  }
}
