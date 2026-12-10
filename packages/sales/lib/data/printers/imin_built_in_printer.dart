import 'dart:io';

import 'package:common/common.dart';
import 'package:flutter/services.dart';
import 'package:imin_printer/enums.dart';
import 'package:imin_printer/imin_printer.dart';
import 'package:imin_printer/imin_style.dart';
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
      _init = null;
      return const BuiltInPrinterStatus.absent();
    }
  }

  Future<void> printPlainText(
    String body, {
    ReceiptLayout layout = const ReceiptLayout(),
  }) async {
    try {
      await _ensureInit();
      await _printUtf8Receipt(body, layout: layout);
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

  Future<void> printReceipt({
    required CompletedSaleEntity sale,
    required StoreSettings store,
    required ReceiptLayout layout,
    required int paperWidthMm,
  }) async {
    try {
      await _ensureInit();
      // iMin built-in fonts are Unicode — ESC/POS CP874 raw prints Thai as
      // mojibake on D4. Use native printText instead.
      final body = ReceiptFormatter.format(
        sale,
        store: store,
        layout: layout,
        paperWidthMm: paperWidthMm,
      );
      final copies = layout.copies.clamp(1, 3);
      for (var i = 0; i < copies; i++) {
        await _printUtf8Receipt(body, layout: layout);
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

  Future<void> _printUtf8Receipt(
    String body, {
    required ReceiptLayout layout,
  }) async {
    final lines = body.split('\n');
    try {
      await _printer.enterPrinterBuffer(true);
      var printedTitle = false;
      for (final raw in lines) {
        final line = raw.trimRight();
        if (line.isEmpty) {
          await _printer.printAndLineFeed();
          continue;
        }
        if (!printedTitle) {
          await _printer.printText(
            line,
            style: IminTextStyle(
              fontSize: 32,
              fontStyle: IminFontStyle.bold,
              align: IminPrintAlign.center,
              wordWrap: true,
            ),
          );
          printedTitle = true;
          continue;
        }
        await _printer.printText(
          line,
          style: IminTextStyle(
            fontSize: 24,
            align: IminPrintAlign.left,
            wordWrap: true,
          ),
        );
      }
      await _printer.printAndFeedPaper(layout.bottomFeedPx.clamp(48, 200));
      if (layout.cutPaper) {
        await _printer.partialCut();
      }
      await _printer.commitPrinterBuffer();
      await _printer.exitPrinterBuffer(true);
    } on Object {
      try {
        await _printer.exitPrinterBuffer(false);
      } on Object {
        // Best-effort discard.
      }
      rethrow;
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
      await _init!.timeout(_statusTimeout);
    } on Object {
      _init = null;
      rethrow;
    }
  }

  Future<void> _start() async {
    final started = await _printer.initPrinter().timeout(_statusTimeout);
    if (started != true) {
      throw const ReceiptPrintException('เริ่มเครื่องพิมพ์ในตัวไม่สำเร็จ');
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
}
