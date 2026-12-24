import 'dart:async';

import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/money_service_order.dart';
import '../../../domain/usecases/money_service_usecases.dart';
import '../../../domain/usecases/print_money_service_slip_usecase.dart';
import 'money_service_history_event.dart';
import 'money_service_history_state.dart';

@injectable
class MoneyServiceHistoryBloc
    extends Bloc<MoneyServiceHistoryEvent, MoneyServiceHistoryState> {
  MoneyServiceHistoryBloc(
    this._watchTodayOrdersUseCase,
    this._printSlipUseCase,
  ) : super(const MoneyServiceHistoryLoading()) {
    on<MoneyServiceHistoryStarted>(_onStarted);
    on<MoneyServiceHistoryDaySelected>(_onDaySelected);
    on<MoneyServiceHistoryReprintRequested>(_onReprint);
    on<MoneyServiceHistoryMessageCleared>(_onClearMessage);
  }

  final WatchTodayMoneyServiceOrdersUseCase _watchTodayOrdersUseCase;
  final PrintMoneyServiceSlipUseCase _printSlipUseCase;
  final StreamController<DateTime> _dayChanges = StreamController<DateTime>();

  DateTime _dayOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  Future<void> _onStarted(
    MoneyServiceHistoryStarted event,
    Emitter<MoneyServiceHistoryState> emit,
  ) async {
    final today = _dayOnly(DateTime.now());
    _dayChanges.add(today);
    emit(const MoneyServiceHistoryLoading());
    await emit.forEach<(DateTime, List<MoneyServiceOrder>)>(
      _dayChanges.stream.distinct().asyncExpand((day) {
        return _watchTodayOrdersUseCase(day: day).map(
          (orders) => (day, orders),
        );
      }),
      onData: (payload) {
        final current = state;
        return MoneyServiceHistoryReady(
          orders: payload.$2,
          day: payload.$1,
          isPrinting:
              current is MoneyServiceHistoryReady && current.isPrinting,
          message:
              current is MoneyServiceHistoryReady ? current.message : null,
        );
      },
      onError: (error, _) => MoneyServiceHistoryFailure(error.toString()),
    );
  }

  void _onDaySelected(
    MoneyServiceHistoryDaySelected event,
    Emitter<MoneyServiceHistoryState> emit,
  ) {
    _dayChanges.add(_dayOnly(event.day));
  }

  Future<void> _onReprint(
    MoneyServiceHistoryReprintRequested event,
    Emitter<MoneyServiceHistoryState> emit,
  ) async {
    final current = state;
    if (current is! MoneyServiceHistoryReady || current.isPrinting) return;

    emit(current.copyWith(isPrinting: true, clearMessage: true));
    final result = await _printSlipUseCase.execute(
      PrintMoneyServiceSlipParams(event.order),
    );
    final latest = state;
    final base = latest is MoneyServiceHistoryReady ? latest : current;
    await result.when(
      success: (_) {
        emit(
          base.copyWith(
            isPrinting: false,
            message: 'พิมพ์สลิป ${event.order.orderNo} แล้ว',
          ),
        );
      },
      failure: (error) {
        emit(
          base.copyWith(
            isPrinting: false,
            message: error.message,
          ),
        );
      },
    );
  }

  void _onClearMessage(
    MoneyServiceHistoryMessageCleared event,
    Emitter<MoneyServiceHistoryState> emit,
  ) {
    final current = state;
    if (current is! MoneyServiceHistoryReady) return;
    emit(current.copyWith(clearMessage: true));
  }

  @override
  Future<void> close() async {
    await _dayChanges.close();
    return super.close();
  }
}
