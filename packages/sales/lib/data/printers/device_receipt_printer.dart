import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/built_in_printer_status.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/receipt_print_exception.dart';
import '../../domain/repositories/receipt_printer.dart';
import 'bluetooth_receipt_printer.dart';
import 'imin_built_in_printer.dart';

@LazySingleton(as: ReceiptPrinter)
class DeviceReceiptPrinter implements ReceiptPrinter {
  const DeviceReceiptPrinter(
    this._builtIn,
    this._bluetooth,
    this._printerSettings,
  );

  final IminBuiltInPrinter _builtIn;
  final BluetoothReceiptPrinter _bluetooth;
  final PrinterSettingsRepository _printerSettings;

  @override
  Future<BuiltInPrinterStatus> builtInPrinterStatus() => _builtIn.status();

  @override
  Future<void> openCashDrawer() => _builtIn.openCashDrawer();

  @override
  Future<void> print(CompletedSaleEntity sale) async {
    final status = await _builtIn.status();
    if (status.ready) {
      final width = await _paperWidthMm();
      await _builtIn.printReceipt(sale: sale, paperWidthMm: width);
      return;
    }
    if (status.present) {
      throw ReceiptPrintException(status.message);
    }
    await _bluetooth.print(sale);
  }

  Future<int> _paperWidthMm() async {
    if (await _printerSettings.hasSavedPaperWidth()) {
      return _printerSettings.getPaperWidthMm();
    }
    return 80;
  }
}
