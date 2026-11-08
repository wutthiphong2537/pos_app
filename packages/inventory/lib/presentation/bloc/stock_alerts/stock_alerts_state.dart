import 'package:equatable/equatable.dart';

import '../../../domain/entities/stock_alerts_snapshot.dart';

sealed class StockAlertsState extends Equatable {
  const StockAlertsState();

  @override
  List<Object?> get props => [];
}

final class StockAlertsInitial extends StockAlertsState {
  const StockAlertsInitial();
}

final class StockAlertsReady extends StockAlertsState {
  const StockAlertsReady(this.snapshot);

  final StockAlertsSnapshot snapshot;

  @override
  List<Object?> get props => [snapshot];
}

final class StockAlertsFailure extends StockAlertsState {
  const StockAlertsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
