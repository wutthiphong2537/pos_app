import 'package:equatable/equatable.dart';

import '../../../domain/entities/money_service_order.dart';

sealed class MoneyServiceHistoryEvent extends Equatable {
  const MoneyServiceHistoryEvent();

  @override
  List<Object?> get props => [];
}

final class MoneyServiceHistoryStarted extends MoneyServiceHistoryEvent {
  const MoneyServiceHistoryStarted();
}

final class MoneyServiceHistoryDaySelected extends MoneyServiceHistoryEvent {
  const MoneyServiceHistoryDaySelected(this.day);

  final DateTime day;

  @override
  List<Object?> get props => [day];
}

final class MoneyServiceHistoryReprintRequested
    extends MoneyServiceHistoryEvent {
  const MoneyServiceHistoryReprintRequested(this.order);

  final MoneyServiceOrder order;

  @override
  List<Object?> get props => [order];
}

final class MoneyServiceHistoryMessageCleared extends MoneyServiceHistoryEvent {
  const MoneyServiceHistoryMessageCleared();
}
