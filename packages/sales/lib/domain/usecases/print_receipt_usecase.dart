import 'package:injectable/injectable.dart';

import '../entities/cart_item_entity.dart';
import '../repositories/receipt_printer.dart';

@injectable
class PrintReceiptUseCase {
  const PrintReceiptUseCase(this._printer);

  final ReceiptPrinter _printer;

  Future<void> call(CompletedSaleEntity sale) => _printer.print(sale);
}
