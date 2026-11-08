import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../../domain/entities/cart_item_entity.dart';
import '../../domain/receipt_print_exception.dart';
import 'esc_pos_receipt_builder.dart';

@lazySingleton
class BluetoothReceiptPrinter {
  const BluetoothReceiptPrinter(this._printerSettings);

  final PrinterSettingsRepository _printerSettings;

  Future<void> print(CompletedSaleEntity sale) async {
    final macAddress = await _printerSettings.getPrinterMacAddress();
    final paperWidthMm = await _printerSettings.getPaperWidthMm();
    final bytes = await EscPosReceiptBuilder.build(
      sale: sale,
      paperWidthMm: paperWidthMm,
    );

    if (macAddress == null || macAddress.isEmpty) {
      throw const ReceiptPrintException(
        'ไม่พบเครื่องพิมพ์ในตัว และยังไม่ได้เลือกเครื่องพิมพ์ Bluetooth',
      );
    }

    final isConnected = await PrintBluetoothThermal.connectionStatus;
    if (!isConnected) {
      final connected = await PrintBluetoothThermal.connect(
        macPrinterAddress: macAddress,
      );
      if (!connected) {
        throw const ReceiptPrintException(
          'ไม่สามารถเชื่อมต่อเครื่องพิมพ์ Bluetooth ได้',
        );
      }
    }

    final success = await PrintBluetoothThermal.writeBytes(bytes);
    if (!success) {
      throw const ReceiptPrintException('ส่งข้อมูลไปเครื่องพิมพ์ไม่สำเร็จ');
    }
  }
}
