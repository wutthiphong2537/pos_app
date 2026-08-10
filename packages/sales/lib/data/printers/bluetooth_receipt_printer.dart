import 'package:common/common.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../../domain/entities/cart_item_entity.dart';
import '../../domain/repositories/receipt_printer.dart';
import 'esc_pos_receipt_builder.dart';
import 'receipt_formatter.dart';

@LazySingleton(as: ReceiptPrinter)
class BluetoothReceiptPrinter implements ReceiptPrinter {
  const BluetoothReceiptPrinter(this._printerSettings);

  final PrinterSettingsRepository _printerSettings;

  @override
  Future<void> print(CompletedSaleEntity sale) async {
    final macAddress = await _printerSettings.getPrinterMacAddress();
    final paperWidthMm = await _printerSettings.getPaperWidthMm();
    final bytes = await EscPosReceiptBuilder.build(
      sale: sale,
      paperWidthMm: paperWidthMm,
    );

    if (macAddress == null || macAddress.isEmpty) {
      final receipt = ReceiptFormatter.format(sale);
      debugPrint('--- RECEIPT START ---\n$receipt--- RECEIPT END ---');
      return;
    }

    final isConnected = await PrintBluetoothThermal.connectionStatus;
    if (!isConnected) {
      final connected = await PrintBluetoothThermal.connect(
        macPrinterAddress: macAddress,
      );
      if (!connected) {
        throw StateError('ไม่สามารถเชื่อมต่อเครื่องพิมพ์ Bluetooth ได้');
      }
    }

    final success = await PrintBluetoothThermal.writeBytes(bytes);
    if (!success) {
      throw StateError('ส่งข้อมูลไปเครื่องพิมพ์ไม่สำเร็จ');
    }
  }
}
