import 'package:common/common.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

import '../../domain/entities/cart_item_entity.dart';
import 'code128_payload.dart';
import 'cp874_encoder.dart';
import 'receipt_block_renderer.dart';

class EscPosReceiptBuilder {
  static Future<List<int>> build({
    required CompletedSaleEntity sale,
    required StoreSettings store,
    required ReceiptLayout layout,
    int paperWidthMm = 58,
  }) async {
    final profile = await CapabilityProfile.load();
    final paperSize = paperWidthMm >= 80 ? PaperSize.mm80 : PaperSize.mm58;
    final generator = Generator(paperSize, profile);
    final bytes = <int>[];

    final lines = ReceiptBlockRenderer.render(
      sale,
      store: store,
      layout: layout,
      paperWidthMm: paperWidthMm,
    );

    for (final line in lines) {
      switch (line.kind) {
        case ReceiptPrintLineKind.feed:
          bytes.addAll(generator.feed(1));
        case ReceiptPrintLineKind.rule:
          final ch = line.text.isNotEmpty ? line.text[0] : '-';
          bytes.addAll(generator.hr(ch: ch));
        case ReceiptPrintLineKind.barcode:
          bytes.addAll(
            generator.barcode(
              Barcode.code128(code128PrinterPayload(line.text).split('')),
              width: paperWidthMm >= 80 ? 2 : 1,
              height: 60,
            ),
          );
        case ReceiptPrintLineKind.qr:
          bytes.addAll(generator.qrcode(line.text));
        case ReceiptPrintLineKind.text:
          final align = switch (line.align) {
            'center' => PosAlign.center,
            'right' => PosAlign.right,
            _ => PosAlign.left,
          };
          final large = line.fontScale >= 1.3;
          bytes.addAll(
            _thai(
              generator,
              line.text,
              styles: PosStyles(
                codeTable: 'CP874',
                align: align,
                bold: line.bold,
                height: large ? PosTextSize.size2 : PosTextSize.size1,
                width: large ? PosTextSize.size2 : PosTextSize.size1,
              ),
            ),
          );
      }
    }

    final feedLines = (layout.bottomFeedPx / 24).round().clamp(1, 8);
    bytes.addAll(generator.feed(feedLines));
    if (layout.cutPaper) {
      bytes.addAll(generator.cut());
    }
    return bytes;
  }

  static Future<List<int>> buildCoupon({
    required String storeName,
    required String body,
    required String barcodePayload,
    int paperWidthMm = 58,
    bool cutPaper = true,
    int bottomFeedPx = 80,
  }) async {
    final profile = await CapabilityProfile.load();
    final paperSize = paperWidthMm >= 80 ? PaperSize.mm80 : PaperSize.mm58;
    final generator = Generator(paperSize, profile);
    const thaiStyle = PosStyles(codeTable: 'CP874');
    const centerStyle = PosStyles(codeTable: 'CP874', align: PosAlign.center);
    final bytes = <int>[];
    for (final raw in body.split('\n')) {
      final line = raw.trimRight();
      if (line.isEmpty) {
        bytes.addAll(generator.feed(1));
        continue;
      }
      bytes.addAll(
        generator.textEncoded(
          encodeCp874(line),
          styles: line == storeName ? centerStyle : thaiStyle,
        ),
      );
    }
    bytes.addAll(
      generator.barcode(
        Barcode.code128(code128PrinterPayload(barcodePayload).split('')),
        width: paperWidthMm >= 80 ? 2 : 1,
        height: 70,
      ),
    );
    final feedLines = (bottomFeedPx / 24).round().clamp(1, 8);
    bytes.addAll(generator.feed(feedLines));
    if (cutPaper) {
      bytes.addAll(generator.cut());
    }
    return bytes;
  }

  static List<int> _thai(
    Generator generator,
    String text, {
    required PosStyles styles,
  }) {
    return generator.textEncoded(encodeCp874(text), styles: styles);
  }
}
