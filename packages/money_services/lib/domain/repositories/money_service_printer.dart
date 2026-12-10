import '../entities/money_service_order.dart';

/// Port for printing a short money-service slip (implemented in data/).
abstract interface class MoneyServicePrinter {
  Future<void> printSlip(MoneyServiceOrder order);
}
