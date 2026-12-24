import 'package:equatable/equatable.dart';

import 'payment_method.dart';

class SaleSummaryEntity extends Equatable {
  const SaleSummaryEntity({
    required this.id,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.itemCount,
    this.paymentMethod = PaymentMethod.cash,
  });

  final String id;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final int itemCount;
  final PaymentMethod paymentMethod;

  bool get isCompleted => status == 'completed';

  @override
  List<Object?> get props => [
    id,
    totalAmount,
    status,
    createdAt,
    itemCount,
    paymentMethod,
  ];
}
