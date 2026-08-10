import 'package:equatable/equatable.dart';

class DailySalesReportEntity extends Equatable {
  const DailySalesReportEntity({
    required this.date,
    required this.totalAmount,
    required this.transactionCount,
  });

  final DateTime date;
  final double totalAmount;
  final int transactionCount;

  @override
  List<Object?> get props => [date, totalAmount, transactionCount];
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
