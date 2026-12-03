import 'dart:io';

import 'package:common/common.dart';
import 'package:flutter/services.dart';
import 'package:imin_printer/imin_printer.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/built_in_printer_status.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/receipt_print_exception.dart';
import 'esc_pos_receipt_builder.dart';

@lazySingleton
class IminBuiltInPrinter {
  IminBuiltInPrinter() : _printer = IminPrinter();

  final IminPrinter _printer;
  Future<void>? _init;

  static const _statusTimeout = Duration(seconds: 3);

  Future<BuiltInPrinterStatus> status() async {
    if (!Platform.isAndroid) {
      return const BuiltInPrinterStatus.absent();
    }

    try {
      await _ensureInit().timeout(_statusTimeout);
      final raw = await _printer.getPrinterStatus().timeout(_statusTimeout);
      final code = int.tryParse('${raw['code']}') ?? -1;
      return BuiltInPrinterStatus.fromCode(code);
    } on Object {
      _init = null;
      return const BuiltInPrinterStatus.absent();
    }
  }

  Future<void> printReceipt({
    required CompletedSaleEntity sale,
    required StoreSettings store,
    required ReceiptLayout layout,
    required int paperWidthMm,
  }) async {
    try {
      await _ensureInit();
      final bytes = await EscPosReceiptBuilder.build(
        sale: sale,
        store: store,
        layout: layout,
        paperWidthMm: paperWidthMm,
      );
      final copies = layout.copies.clamp(1, 3);
      for (var i = 0; i < copies; i++) {
        // Prefer ESC/POS raw bytes (CP874) over printTextBitmap which printed
        // blank paper on device.
        await _printer.enterPrinterBuffer(true);
        await _printer.sendRAWData(Uint8List.fromList(bytes));
        await _printer.exitPrinterBuffer(true);
      }
    } on ReceiptPrintException {
      _init = null;
      rethrow;
    } on PlatformException catch (error) {
      _init = null;
      throw ReceiptPrintException(
        'พิมพ์ด้วยเครื่องในตัวไม่สำเร็จ: ${error.message ?? error.code}',
      );
    } on Object catch (error) {
      _init = null;
      throw ReceiptPrintException('พิมพ์ด้วยเครื่องในตัวไม่สำเร็จ: $error');
    }
  }

  Future<void> openCashDrawer() async {
    final current = await status();
    if (!current.present) {
      return;
    }
    await _printer.openCashBox();
  }

  Future<void> _ensureInit() async {
    try {
      _init ??= _start();
      await _init;
    } on Object {
      _init = null;
      rethrow;
    }
  }

  Future<void> _start() async {
    final started = await _printer.initPrinter();
    if (started != true) {
      throw const ReceiptPrintException('เริ่มเครื่องพิมพ์ในตัวไม่สำเร็จ');
    }
    await Future<void>.delayed(const Duration(seconds: 1));
  }
}
