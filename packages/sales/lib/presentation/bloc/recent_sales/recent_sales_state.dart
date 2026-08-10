import 'package:equatable/equatable.dart';

import '../../../domain/entities/sale_summary_entity.dart';

sealed class RecentSalesState extends Equatable {
  const RecentSalesState();

  @override
  List<Object?> get props => [];
}

final class RecentSalesInitial extends RecentSalesState {
  const RecentSalesInitial();
}

final class RecentSalesLoading extends RecentSalesState {
  const RecentSalesLoading();
}

final class RecentSalesReady extends RecentSalesState {
  const RecentSalesReady({
    required this.sales,
    this.voidingSaleId,
    this.message,
  });

  final List<SaleSummaryEntity> sales;
  final String? voidingSaleId;
  final String? message;

  RecentSalesReady copyWith({
    List<SaleSummaryEntity>? sales,
    String? voidingSaleId,
    String? message,
    bool clearMessage = false,
    bool clearVoiding = false,
  }) {
    return RecentSalesReady(
      sales: sales ?? this.sales,
      voidingSaleId: clearVoiding ? null : voidingSaleId ?? this.voidingSaleId,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [sales, voidingSaleId, message];
}

final class RecentSalesFailure extends RecentSalesState {
  const RecentSalesFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
