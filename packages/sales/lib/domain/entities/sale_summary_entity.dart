import 'package:equatable/equatable.dart';

class SaleSummaryEntity extends Equatable {
  const SaleSummaryEntity({
    required this.id,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.itemCount,
  });

  final String id;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final int itemCount;

  bool get isCompleted => status == 'completed';

  @override
  List<Object?> get props => [id, totalAmount, status, createdAt, itemCount];
}
