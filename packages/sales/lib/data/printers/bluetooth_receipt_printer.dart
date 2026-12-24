import 'package:common/common.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../../domain/entities/cart_item_entity.dart';
import '../../domain/receipt_print_exception.dart';
import 'esc_pos_receipt_builder.dart';

@lazySingleton
class BluetoothReceiptPrinter {
  const BluetoothReceiptPrinter(this._printerSettings);

  final PrinterSettingsRepository _printerSettings;

  Future<void> print(
    CompletedSaleEntity sale, {
    required StoreSettings store,
    required ReceiptLayout layout,
  }) async {
    final macAddress = await _printerSettings.getPrinterMacAddress();
    final paperWidthMm = await _printerSettings.getPaperWidthMm();
    final bytes = await EscPosReceiptBuilder.build(
      sale: sale,
      store: store,
      layout: layout,
      paperWidthMm: paperWidthMm,
    );

    if (macAddress == null || macAddress.isEmpty) {
      throw const ReceiptPrintException(
        'ไม่พบเครื่องพิมพ์ในตัว และยังไม่ได้เลือกเครื่องพิมพ์ Bluetooth',
      );
    }

    final permissionGranted =
        await PrintBluetoothThermal.isPermissionBluetoothGranted;
    if (!permissionGranted) {
      throw const ReceiptPrintException(
        'แอปยังไม่มีสิทธิ์ Bluetooth — เปิดสิทธิ์ Nearby devices / Bluetooth '
        'ในการตั้งค่าเครื่อง แล้วลองใหม่',
      );
    }

    final bluetoothOn = await PrintBluetoothThermal.bluetoothEnabled;
    if (!bluetoothOn) {
      throw const ReceiptPrintException(
        'Bluetooth ปิดอยู่ กรุณาเปิด Bluetooth แล้วลองใหม่',
      );
    }

    try {
      await PrintBluetoothThermal.disconnect;
      final connected = await PrintBluetoothThermal.connect(
        macPrinterAddress: macAddress,
      );
      if (!connected) {
        throw const ReceiptPrintException(
          'ไม่สามารถเชื่อมต่อเครื่องพิมพ์ Bluetooth ได้ '
          'ตรวจว่าเครื่องพิมพ์เปิดอยู่และจับคู่แล้ว',
        );
      }

      final copies = layout.copies.clamp(1, 3);
      for (var i = 0; i < copies; i++) {
        final success = await PrintBluetoothThermal.writeBytes(bytes);
        if (!success) {
          throw const ReceiptPrintException(
            'ส่งข้อมูลไปเครื่องพิมพ์ Bluetooth ไม่สำเร็จ',
          );
        }
      }
    } on ReceiptPrintException {
      rethrow;
    } on PlatformException catch (error) {
      throw ReceiptPrintException(
        'พิมพ์ Bluetooth ไม่สำเร็จ: ${error.message ?? error.code}',
      );
    } on Object catch (error) {
      throw ReceiptPrintException('พิมพ์ Bluetooth ไม่สำเร็จ: $error');
    }
  }

  Future<void> printBytes(List<int> bytes) async {
    final macAddress = await _printerSettings.getPrinterMacAddress();
    if (macAddress == null || macAddress.isEmpty) {
      throw const ReceiptPrintException(
        'ไม่พบเครื่องพิมพ์ในตัว และยังไม่ได้เลือกเครื่องพิมพ์ Bluetooth',
      );
    }
    final permissionGranted =
        await PrintBluetoothThermal.isPermissionBluetoothGranted;
    if (!permissionGranted) {
      throw const ReceiptPrintException(
        'แอปยังไม่มีสิทธิ์ Bluetooth — เปิดสิทธิ์ Nearby devices / Bluetooth '
        'ในการตั้งค่าเครื่อง แล้วลองใหม่',
      );
    }
    final bluetoothOn = await PrintBluetoothThermal.bluetoothEnabled;
    if (!bluetoothOn) {
      throw const ReceiptPrintException(
        'Bluetooth ปิดอยู่ กรุณาเปิด Bluetooth แล้วลองใหม่',
      );
    }
    try {
      await PrintBluetoothThermal.disconnect;
      final connected = await PrintBluetoothThermal.connect(
        macPrinterAddress: macAddress,
      );
      if (!connected) {
        throw const ReceiptPrintException(
          'ไม่สามารถเชื่อมต่อเครื่องพิมพ์ Bluetooth ได้ '
          'ตรวจว่าเครื่องพิมพ์เปิดอยู่และจับคู่แล้ว',
        );
      }
      final success = await PrintBluetoothThermal.writeBytes(bytes);
      if (!success) {
        throw const ReceiptPrintException(
          'ส่งข้อมูลไปเครื่องพิมพ์ Bluetooth ไม่สำเร็จ',
        );
      }
    } on ReceiptPrintException {
      rethrow;
    } on PlatformException catch (error) {
      throw ReceiptPrintException(
        'พิมพ์ Bluetooth ไม่สำเร็จ: ${error.message ?? error.code}',
      );
    } on Object catch (error) {
      throw ReceiptPrintException('พิมพ์ Bluetooth ไม่สำเร็จ: $error');
    }
  }
}
