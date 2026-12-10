import 'package:equatable/equatable.dart';

import '../../../domain/entities/money_service_order.dart';

sealed class MoneyServiceConfirmState extends Equatable {
  const MoneyServiceConfirmState();

  @override
  List<Object?> get props => [];
}

final class MoneyServiceConfirmInitial extends MoneyServiceConfirmState {
  const MoneyServiceConfirmInitial();
}

final class MoneyServiceConfirmLoading extends MoneyServiceConfirmState {
  const MoneyServiceConfirmLoading();
}

final class MoneyServiceConfirmSuccess extends MoneyServiceConfirmState {
  const MoneyServiceConfirmSuccess(this.order);

  final MoneyServiceOrder order;

  @override
  List<Object?> get props => [order];
}

final class MoneyServiceConfirmFailure extends MoneyServiceConfirmState {
  const MoneyServiceConfirmFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}