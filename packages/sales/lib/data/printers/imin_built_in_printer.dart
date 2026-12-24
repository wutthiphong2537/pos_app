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
import 'code128_payload.dart';
import 'receipt_block_renderer.dart';

@lazySingleton
class IminBuiltInPrinter {
  IminBuiltInPrinter() : _printer = IminPrinter();

  final IminPrinter _printer;
  Future<void>? _init;
  Future<void> _printChain = Future<void>.value();
  bool _recentlyPrinted = false;

  static const _statusTimeout = Duration(seconds: 3);
  static const _readyPoll = Duration(milliseconds: 300);
  static const _readyTimeout = Duration(seconds: 8);

  Future<BuiltInPrinterStatus> status() async {
    if (!Platform.isAndroid) {
      return const BuiltInPrinterStatus.absent();
    }
    final current = await _readStatus();
    if (current.ready) {
      _recentlyPrinted = false;
    }
    return current;
  }

  /// Waits until the built-in printer is idle after a slip/cut.
  ///
  /// `commitPrinterBuffer` returns before paper feed and cut finish, so the
  /// next coupon must not treat a busy printer as missing.
  Future<BuiltInPrinterStatus> waitUntilReady() async {
    var current = await status();
    if (current.ready || !Platform.isAndroid) {
      return current;
    }
    if (!current.present && !_recentlyPrinted) {
      return current;
    }

    final deadline = DateTime.now().add(_readyTimeout);
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(_readyPoll);
      current = await status();
      if (current.ready) {
        return current;
      }
      if (!current.present && !_recentlyPrinted) {
        return current;
      }
    }
    return current;
  }

  Future<BuiltInPrinterStatus> _readStatus() async {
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

  Future<T> _enqueuePrint<T>(Future<T> Function() job) {
    final result = _printChain.then((_) => job());
    _printChain = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<void> printFormattedLines(
    List<ReceiptPrintLine> lines, {
    ReceiptLayout layout = const ReceiptLayout(),
  }) {
    return _enqueuePrint(() async {
      try {
        await waitUntilReady();
        await _ensureInit();
        final copies = layout.copies.clamp(1, 3);
        for (var i = 0; i < copies; i++) {
          await _printReceiptLines(lines, layout: layout);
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
    });
  }

  Future<void> printPlainText(
    String body, {
    ReceiptLayout layout = const ReceiptLayout(),
  }) {
    return _enqueuePrint(() => _printPlainText(body, layout: layout));
  }

  Future<void> _printPlainText(
    String body, {
    required ReceiptLayout layout,
  }) async {
    try {
      await waitUntilReady();
      await _ensureInit();
      final lines = <ReceiptPrintLine>[];
      var printedTitle = false;
      for (final raw in body.split('\n')) {
        final line = raw.trimRight();
        if (line.isEmpty) {
          lines.add(
            const ReceiptPrintLine(text: '', kind: ReceiptPrintLineKind.feed),
          );
          continue;
        }
        if (!printedTitle) {
          lines.add(
            ReceiptPrintLine(
              text: line,
              align: 'center',
              fontScale: 1.3,
              bold: true,
            ),
          );
          printedTitle = true;
        } else {
          lines.add(ReceiptPrintLine(text: line));
        }
      }
      await _printReceiptLines(lines, layout: layout);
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
  }) {
    return _enqueuePrint(
      () => _printReceipt(
        sale: sale,
        store: store,
        layout: layout,
        paperWidthMm: paperWidthMm,
      ),
    );
  }

  Future<void> _printReceipt({
    required CompletedSaleEntity sale,
    required StoreSettings store,
    required ReceiptLayout layout,
    required int paperWidthMm,
  }) async {
    try {
      await waitUntilReady();
      await _ensureInit();
      // iMin built-in fonts are Unicode — ESC/POS CP874 raw prints Thai as
      // mojibake on D4. Use native printText instead.
      final lines = ReceiptBlockRenderer.render(
        sale,
        store: store,
        layout: layout,
        paperWidthMm: paperWidthMm,
      );
      final copies = layout.copies.clamp(1, 3);
      for (var i = 0; i < copies; i++) {
        await _printReceiptLines(lines, layout: layout);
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

  Future<void> _printReceiptLines(
    List<ReceiptPrintLine> lines, {
    required ReceiptLayout layout,
  }) async {
    try {
      await _printer.enterPrinterBuffer(true);
      for (final line in lines) {
        switch (line.kind) {
          case ReceiptPrintLineKind.feed:
            await _printer.printAndLineFeed();
          case ReceiptPrintLineKind.barcode:
            await _printer.printBarCode(
              IminBarcodeType.code128,
              code128PrinterPayload(line.text),
              style: IminBarCodeStyle(
                align: IminPrintAlign.center,
                position: IminBarcodeTextPos.textBelow,
              ),
            );
          case ReceiptPrintLineKind.qr:
            await _printer.setAlignment(IminPrintAlign.center);
            await _printer.printQrCode(
              line.text,
              qrCodeStyle: IminQrCodeStyle(
                qrSize: 6,
                align: IminPrintAlign.center,
                errorCorrectionLevel: IminQrcodeCorrectionLevel.levelM,
              ),
            );
            await _printer.setAlignment(IminPrintAlign.left);
          case ReceiptPrintLineKind.rule:
          case ReceiptPrintLineKind.text:
            final align = switch (line.align) {
              'center' => IminPrintAlign.center,
              'right' => IminPrintAlign.right,
              _ => IminPrintAlign.left,
            };
            await _printer.printText(
              line.text,
              style: IminTextStyle(
                fontSize: (24 * line.fontScale).round().clamp(18, 44),
                fontStyle: line.bold
                    ? IminFontStyle.bold
                    : IminFontStyle.normal,
                align: align,
                wordWrap: true,
              ),
            );
        }
      }
      await _printer.printAndFeedPaper(layout.bottomFeedPx.clamp(48, 200));
      if (layout.cutPaper) {
        await _printer.partialCut();
      }
      await _printer.commitPrinterBuffer();
      await _printer.exitPrinterBuffer(true);
      _recentlyPrinted = true;
      await waitUntilReady();
    } on Object {
      try {
        await _printer.exitPrinterBuffer(false);
      } on Object {
        // Best-effort discard.
      }
      rethrow;
    }
  }

  Future<void> printCouponSlip({
    required String body,
    required String barcodePayload,
    required ReceiptLayout layout,
  }) {
    return _enqueuePrint(
      () => _printCouponSlip(
        body: body,
        barcodePayload: barcodePayload,
        layout: layout,
      ),
    );
  }

  Future<void> _printCouponSlip({
    required String body,
    required String barcodePayload,
    required ReceiptLayout layout,
  }) async {
    try {
      await waitUntilReady();
      await _ensureInit();
      await _printer.enterPrinterBuffer(true);
      var printedTitle = false;
      for (final raw in body.split('\n')) {
        final line = raw.trimRight();
        if (line.isEmpty) {
          await _printer.printAndLineFeed();
          continue;
        }
        await _printer.printText(
          line,
          style: IminTextStyle(
            fontSize: printedTitle ? 24 : 32,
            fontStyle: printedTitle ? IminFontStyle.normal : IminFontStyle.bold,
            align: printedTitle ? IminPrintAlign.left : IminPrintAlign.center,
            wordWrap: true,
          ),
        );
        printedTitle = true;
      }
      await _printer.printBarCode(
        IminBarcodeType.code128,
        code128PrinterPayload(barcodePayload),
        style: IminBarCodeStyle(
          align: IminPrintAlign.center,
          position: IminBarcodeTextPos.textBelow,
        ),
      );
      await _printer.printAndFeedPaper(layout.bottomFeedPx.clamp(48, 200));
      await _printer.partialCut();
      await _printer.commitPrinterBuffer();
      await _printer.exitPrinterBuffer(true);
      _recentlyPrinted = true;
      await waitUntilReady();
    } on ReceiptPrintException {
      _init = null;
      await _discardPrinterBuffer();
      rethrow;
    } on PlatformException catch (error) {
      _init = null;
      await _discardPrinterBuffer();
      throw ReceiptPrintException(
        'พิมพ์คูปองไม่สำเร็จ: ${error.message ?? error.code}',
      );
    } on Object catch (error) {
      _init = null;
      await _discardPrinterBuffer();
      throw ReceiptPrintException('พิมพ์คูปองไม่สำเร็จ: $error');
    }
  }

  Future<void> _discardPrinterBuffer() async {
    try {
      await _printer.exitPrinterBuffer(false);
    } on Object {
      // Best-effort discard.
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
