import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/repositories/money_service_repository.dart';
import '../../../domain/usecases/money_service_usecases.dart';
import '../../../domain/usecases/print_money_service_slip_usecase.dart';
import 'money_service_confirm_event.dart';
import 'money_service_confirm_state.dart';

@injectable
class MoneyServiceConfirmBloc
    extends Bloc<MoneyServiceConfirmEvent, MoneyServiceConfirmState> {
  MoneyServiceConfirmBloc(
    this._createOrderUseCase,
    this._printSlipUseCase,
  ) : super(const MoneyServiceConfirmInitial()) {
    on<MoneyServiceOrderSubmitted>(_onSubmitted);
    on<MoneyServiceConfirmReset>(_onReset);
  }

  final CreateMoneyServiceOrderUseCase _createOrderUseCase;
  final PrintMoneyServiceSlipUseCase _printSlipUseCase;

  Future<void> _onSubmitted(
    MoneyServiceOrderSubmitted event,
    Emitter<MoneyServiceConfirmState> emit,
  ) async {
    emit(const MoneyServiceConfirmLoading());

    final createResult = await _createOrderUseCase.execute(
      CreateMoneyServiceOrderParams(
        input: CreateMoneyServiceOrderInput(
          type: event.type,
          principalSatang: event.principalSatang,
          feeDiscountSatang: event.feeDiscountSatang,
          phone: event.phone,
          carrierId: event.carrierId,
          bankName: event.bankName,
          bankAccountNumber: event.bankAccountNumber,
          note: event.note,
          cashierUid: event.cashierUid,
          cashierName: event.cashierName,
        ),
      ),
    );

    await createResult.when(
      success: (order) async {
        try {
          await _printSlipUseCase.execute(PrintMoneyServiceSlipParams(order));
        } on Object {
          // Order saved; print is best-effort.
        }
        emit(MoneyServiceConfirmSuccess(order));
      },
      failure: (error) => emit(MoneyServiceConfirmFailure(error.message)),
    );
  }

  void _onReset(
    MoneyServiceConfirmReset event,
    Emitter<MoneyServiceConfirmState> emit,
  ) {
    emit(const MoneyServiceConfirmInitial());
  }
}