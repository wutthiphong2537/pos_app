import 'dart:io';

import 'package:flutter/services.dart';
import 'package:imin_printer/enums.dart';
import 'package:imin_printer/imin_printer.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/built_in_printer_status.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/receipt_print_exception.dart';
import 'receipt_formatter.dart';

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
      // Non-iMin devices (or hung SDK) must not block settings UI forever.
      _init = null;
      return const BuiltInPrinterStatus.absent();
    }
  }

  Future<void> printReceipt({
    required CompletedSaleEntity sale,
    required int paperWidthMm,
  }) async {
    try {
      await _ensureInit();
      await _printer.setTextWidth(paperWidthMm >= 80 ? 576 : 384);
      await _printer.setTextSize(26);
      await _printer.setAlignment(IminPrintAlign.left);
      final receipt = ReceiptFormatter.format(sale, paperWidthMm: paperWidthMm);
      for (final line in receipt.split('\n')) {
        if (line.isEmpty) {
          continue;
        }
        await _printer.printText(line);
      }
      await _printer.printAndFeedPaper(100);
      await _printer.partialCut();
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
