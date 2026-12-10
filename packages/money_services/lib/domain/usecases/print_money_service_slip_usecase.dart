import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/money_service_order.dart';
import '../repositories/money_service_printer.dart';

class PrintMoneyServiceSlipParams {
  const PrintMoneyServiceSlipParams(this.order);

  final MoneyServiceOrder order;
}

@injectable
class PrintMoneyServiceSlipUseCase
    extends BaseUseCase<PrintMoneyServiceSlipParams, void> {
  PrintMoneyServiceSlipUseCase(this._printer);

  final MoneyServicePrinter _printer;

  @override
  Future<void> call(PrintMoneyServiceSlipParams params) {
    return _printer.printSlip(params.order);
  }
}
