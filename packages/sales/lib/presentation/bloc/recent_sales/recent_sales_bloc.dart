import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/sale_management_usecases.dart';
import 'recent_sales_event.dart';
import 'recent_sales_state.dart';

@injectable
class RecentSalesBloc extends Bloc<RecentSalesEvent, RecentSalesState> {
  RecentSalesBloc(
    this._getRecentSalesUseCase,
    this._voidSaleUseCase,
  ) : super(const RecentSalesInitial()) {
    on<RecentSalesStarted>(_onStarted);
    on<RecentSaleVoidRequested>(_onVoidRequested);
  }

  final GetRecentSalesUseCase _getRecentSalesUseCase;
  final VoidSaleUseCase _voidSaleUseCase;

  Future<void> _onStarted(
    RecentSalesStarted event,
    Emitter<RecentSalesState> emit,
  ) async {
    emit(const RecentSalesLoading());
    try {
      final sales = await _getRecentSalesUseCase();
      emit(RecentSalesReady(sales: sales));
    } catch (e) {
      emit(RecentSalesFailure(e.toString()));
    }
  }

  Future<void> _onVoidRequested(
    RecentSaleVoidRequested event,
    Emitter<RecentSalesState> emit,
  ) async {
    final current = state;
    if (current is! RecentSalesReady) {
      return;
    }

    emit(current.copyWith(voidingSaleId: event.saleId, clearMessage: true));
    try {
      await _voidSaleUseCase(event.saleId);
      final sales = await _getRecentSalesUseCase();
      emit(
        RecentSalesReady(
          sales: sales,
          message: 'ยกเลิกบิลสำเร็จ',
        ),
      );
    } on UnknownException catch (e) {
      emit(current.copyWith(
        clearVoiding: true,
        message: e.message,
      ));
    } catch (e) {
      emit(current.copyWith(
        clearVoiding: true,
        message: e.toString(),
      ));
    }
  }
}
