import '../entities/built_in_printer_status.dart';
import '../entities/cart_item_entity.dart';

abstract interface class ReceiptPrinter {
  Future<void> print(CompletedSaleEntity sale);

  Future<void> printCoupon({
    required String storeName,
    required String body,
    required String barcodePayload,
  });

  Future<void> openCashDrawer();

  Future<BuiltInPrinterStatus> builtInPrinterStatus();
}
