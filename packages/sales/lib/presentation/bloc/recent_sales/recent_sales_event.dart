import 'package:equatable/equatable.dart';

sealed class RecentSalesEvent extends Equatable {
  const RecentSalesEvent();

  @override
  List<Object?> get props => [];
}

final class RecentSalesStarted extends RecentSalesEvent {
  const RecentSalesStarted();
}

final class RecentSaleVoidRequested extends RecentSalesEvent {
  const RecentSaleVoidRequested(this.saleId);

  final String saleId;

  @override
  List<Object?> get props => [saleId];
}
