import 'package:common/common.dart';
import 'package:flutter/services.dart';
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
    final macAddress = await _printerSettings.getPrinterMacAddress();
    final hasBluetooth = macAddress != null && macAddress.isNotEmpty;

    final status = await _builtIn.status();
    if (status.ready) {
      try {
        final width = await _paperWidthMm();
        await _builtIn.printReceipt(sale: sale, paperWidthMm: width);
        return;
      } on Object catch (error) {
        if (!hasBluetooth) {
          throw _asPrintException(error);
        }
        // Built-in reported ready but failed (common on non-iMin / SDK NPE) —
        // fall back to the saved Bluetooth printer.
      }
    } else if (status.present && !hasBluetooth) {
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

  static ReceiptPrintException _asPrintException(Object error) {
    if (error is ReceiptPrintException) {
      return error;
    }
    if (error is PlatformException) {
      return ReceiptPrintException(
        'พิมพ์ด้วยเครื่องในตัวไม่สำเร็จ: ${error.message ?? error.code}',
      );
    }
    return ReceiptPrintException(error.toString());
  }
}
