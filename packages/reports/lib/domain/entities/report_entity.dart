import 'package:equatable/equatable.dart';

class DailySalesReportEntity extends Equatable {
  const DailySalesReportEntity({
    required this.date,
    required this.totalAmount,
    required this.transactionCount,
    this.byPaymentMethod = const [],
  });

  final DateTime date;
  final double totalAmount;
  final int transactionCount;
  final List<PaymentMethodSalesEntity> byPaymentMethod;

  @override
  List<Object?> get props =>
      [date, totalAmount, transactionCount, byPaymentMethod];
}

class PaymentMethodSalesEntity extends Equatable {
  const PaymentMethodSalesEntity({
    required this.method,
    required this.label,
    required this.amount,
    required this.count,
  });

  final String method;
  final String label;
  final double amount;
  final int count;

  @override
  List<Object?> get props => [method, label, amount, count];
}

class TopProductReportEntity extends Equatable {
  const TopProductReportEntity({
    required this.productName,
    required this.quantitySold,
    required this.revenue,
  });

  final String productName;
  final int quantitySold;
  final double revenue;

  @override
  List<Object?> get props => [productName, quantitySold, revenue];
}
