import 'package:equatable/equatable.dart';

import '../../../domain/entities/report_entity.dart';

sealed class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => [];
}

final class ReportsInitial extends ReportsState {
  const ReportsInitial();
}

final class ReportsLoading extends ReportsState {
  const ReportsLoading();
}

final class ReportsReady extends ReportsState {
  const ReportsReady({
    required this.selectedDate,
    required this.dailyReport,
    required this.topProducts,
  });

  final DateTime selectedDate;
  final DailySalesReportEntity dailyReport;
  final List<TopProductReportEntity> topProducts;

  @override
  List<Object?> get props => [selectedDate, dailyReport, topProducts];
}

final class ReportsFailure extends ReportsState {
  const ReportsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
