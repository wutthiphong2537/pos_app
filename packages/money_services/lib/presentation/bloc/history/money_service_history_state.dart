import 'package:equatable/equatable.dart';

import '../../../domain/entities/money_service_order.dart';

sealed class MoneyServiceHistoryState extends Equatable {
  const MoneyServiceHistoryState();

  @override
  List<Object?> get props => [];
}

final class MoneyServiceHistoryLoading extends MoneyServiceHistoryState {
  const MoneyServiceHistoryLoading();
}

final class MoneyServiceHistoryReady extends MoneyServiceHistoryState {
  const MoneyServiceHistoryReady({
    required this.orders,
    this.isPrinting = false,
    this.message,
  });

  final List<MoneyServiceOrder> orders;
  final bool isPrinting;
  final String? message;

  MoneyServiceHistoryReady copyWith({
    List<MoneyServiceOrder>? orders,
    bool? isPrinting,
    String? message,
    bool clearMessage = false,
  }) {
    return MoneyServiceHistoryReady(
      orders: orders ?? this.orders,
      isPrinting: isPrinting ?? this.isPrinting,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [orders, isPrinting, message];
}

final class MoneyServiceHistoryFailure extends MoneyServiceHistoryState {
  const MoneyServiceHistoryFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
