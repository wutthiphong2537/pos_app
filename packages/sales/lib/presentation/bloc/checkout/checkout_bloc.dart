import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/complete_sale_usecase.dart';
import '../../../domain/usecases/open_cash_drawer_usecase.dart';
import 'checkout_event.dart';
import 'checkout_state.dart';

@injectable
class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc(
    this._completeSaleUseCase,
    this._openCashDrawerUseCase,
    this._printProfiles,
  ) : super(const CheckoutInitial()) {
    on<CheckoutSubmitted>(_onSubmitted);
    on<CheckoutReset>(_onReset);
  }

  final CompleteSaleUseCase _completeSaleUseCase;
  final OpenCashDrawerUseCase _openCashDrawerUseCase;
  final PrintProfileRepository _printProfiles;

  Future<void> _onSubmitted(
    CheckoutSubmitted event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(const CheckoutLoading());

    final result = await _completeSaleUseCase.execute(
      CompleteSaleParams(
        items: event.items,
        amountReceived: event.amountReceived,
        paymentMethod: event.paymentMethod,
        customer: event.customer,
        pointsToRedeem: event.pointsToRedeem,
        manualDiscount: event.manualDiscount,
        couponCode: event.couponCode,
      ),
    );

    await result.when(
      success: (sale) async {
        final layout = await _printProfiles.getActiveReceiptLayout();
        if (layout.openDrawerOnCash && sale.paymentMethod.recordsChange) {
          try {
            await _openCashDrawerUseCase();
          } on Object {
            // ลิ้นชักเป็นอุปกรณ์เสริม การขายยังสำเร็จ
          }
        }
        emit(
          CheckoutSuccess(
            sale,
            autoPrint: layout.autoPrintOnSale,
            hasCustomer: event.customer != null,
          ),
        );
      },
      failure: (error) => emit(CheckoutFailure(error.message)),
    );
  }

  void _onReset(CheckoutReset event, Emitter<CheckoutState> emit) {
    emit(const CheckoutInitial());
  }
}
