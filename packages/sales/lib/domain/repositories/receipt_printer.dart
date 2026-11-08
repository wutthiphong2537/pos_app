import '../entities/built_in_printer_status.dart';
import '../entities/cart_item_entity.dart';

abstract interface class ReceiptPrinter {
  Future<void> print(CompletedSaleEntity sale);

  Future<void> openCashDrawer();

  Future<BuiltInPrinterStatus> builtInPrinterStatus();
}
