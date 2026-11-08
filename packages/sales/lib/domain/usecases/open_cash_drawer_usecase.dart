import 'package:injectable/injectable.dart';

import '../repositories/receipt_printer.dart';

@injectable
class OpenCashDrawerUseCase {
  const OpenCashDrawerUseCase(this._printer);

  final ReceiptPrinter _printer;

  Future<void> call() => _printer.openCashDrawer();
}
