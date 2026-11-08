import 'package:equatable/equatable.dart';

import '../../../domain/entities/stock_alerts_snapshot.dart';

sealed class StockAlertsEvent extends Equatable {
  const StockAlertsEvent();

  @override
  List<Object?> get props => [];
}

final class StockAlertsStarted extends StockAlertsEvent {
  const StockAlertsStarted();
}

final class StockAlertsDataReceived extends StockAlertsEvent {
  const StockAlertsDataReceived(this.snapshot);

  final StockAlertsSnapshot snapshot;

  @override
  List<Object?> get props => [snapshot];
}

final class StockAlertsStreamFailed extends StockAlertsEvent {
  const StockAlertsStreamFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
