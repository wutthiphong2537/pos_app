import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/complete_sale_usecase.dart';
import 'checkout_event.dart';
import 'checkout_state.dart';

@injectable
class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc(this._completeSaleUseCase) : super(const CheckoutInitial()) {
    on<CheckoutSubmitted>(_onSubmitted);
    on<CheckoutReset>(_onReset);
  }

  final CompleteSaleUseCase _completeSaleUseCase;

  Future<void> _onSubmitted(
    CheckoutSubmitted event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(const CheckoutLoading());

    final result = await _completeSaleUseCase.execute(
      CompleteSaleParams(
        items: event.items,
        cashReceived: event.cashReceived,
      ),
    );

    await result.when(
      success: (sale) => emit(CheckoutSuccess(sale)),
      failure: (error) => emit(CheckoutFailure(error.message)),
    );
  }

  void _onReset(CheckoutReset event, Emitter<CheckoutState> emit) {
    emit(const CheckoutInitial());
  }
}
