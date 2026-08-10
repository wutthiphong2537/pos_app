import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/get_reports_usecases.dart';
import 'reports_event.dart';
import 'reports_state.dart';

@injectable
class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  ReportsBloc(
    this._getDailySalesReportUseCase,
    this._getTopProductsReportUseCase,
  ) : super(const ReportsInitial()) {
    on<ReportsStarted>(_onStarted);
    on<ReportsDateChanged>(_onDateChanged);
  }

  final GetDailySalesReportUseCase _getDailySalesReportUseCase;
  final GetTopProductsReportUseCase _getTopProductsReportUseCase;

  Future<void> _onStarted(
    ReportsStarted event,
    Emitter<ReportsState> emit,
  ) async {
    await _load(emit, DateTime.now());
  }

  Future<void> _onDateChanged(
    ReportsDateChanged event,
    Emitter<ReportsState> emit,
  ) async {
    await _load(emit, event.date);
  }

  Future<void> _load(Emitter<ReportsState> emit, DateTime date) async {
    emit(const ReportsLoading());
    try {
      final day = DateTime(date.year, date.month, date.day);
      final daily = await _getDailySalesReportUseCase(
        GetDailySalesReportParams(date: day),
      );
      final top = await _getTopProductsReportUseCase(
        GetTopProductsReportParams(
          from: day,
          to: day.add(const Duration(days: 1)),
        ),
      );
      emit(ReportsReady(
        selectedDate: day,
        dailyReport: daily,
        topProducts: top,
      ));
    } catch (e) {
      emit(ReportsFailure(e.toString()));
    }
  }
}
