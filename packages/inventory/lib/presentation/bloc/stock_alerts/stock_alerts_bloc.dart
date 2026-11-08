import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/stock_alerts_snapshot.dart';
import '../../../domain/usecases/watch_stock_alerts_usecase.dart';
import 'stock_alerts_event.dart';
import 'stock_alerts_state.dart';

@injectable
class StockAlertsBloc extends Bloc<StockAlertsEvent, StockAlertsState> {
  StockAlertsBloc(this._watchStockAlertsUseCase)
      : super(const StockAlertsInitial()) {
    on<StockAlertsStarted>(_onStarted);
    on<StockAlertsDataReceived>(_onDataReceived);
    on<StockAlertsStreamFailed>(_onStreamFailed);
  }

  final WatchStockAlertsUseCase _watchStockAlertsUseCase;
  StreamSubscription<StockAlertsSnapshot>? _subscription;

  Future<void> _onStarted(
    StockAlertsStarted event,
    Emitter<StockAlertsState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = _watchStockAlertsUseCase().listen(
      (snapshot) => add(StockAlertsDataReceived(snapshot)),
      onError: (Object error) =>
          add(StockAlertsStreamFailed(error.toString())),
    );
  }

  void _onDataReceived(
    StockAlertsDataReceived event,
    Emitter<StockAlertsState> emit,
  ) {
    emit(StockAlertsReady(event.snapshot));
  }

  void _onStreamFailed(
    StockAlertsStreamFailed event,
    Emitter<StockAlertsState> emit,
  ) {
    emit(StockAlertsFailure(event.message));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
