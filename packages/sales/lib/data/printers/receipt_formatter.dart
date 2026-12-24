import 'package:common/common.dart';

import '../../domain/entities/cart_item_entity.dart';
import 'receipt_block_renderer.dart';

class ReceiptFormatter {
  static String format(
    CompletedSaleEntity sale, {
    required StoreSettings store,
    required ReceiptLayout layout,
    int paperWidthMm = 58,
  }) {
    final lines = ReceiptBlockRenderer.render(
      sale,
      store: store,
      layout: layout,
      paperWidthMm: paperWidthMm,
    );
    final buffer = StringBuffer();
    for (final line in lines) {
      switch (line.kind) {
        case ReceiptPrintLineKind.feed:
          buffer.writeln();
        case ReceiptPrintLineKind.qr:
          buffer.writeln('QR: ${line.text}');
        case ReceiptPrintLineKind.barcode:
          buffer.writeln('[BARCODE: ${line.text}]');
        case ReceiptPrintLineKind.rule:
        case ReceiptPrintLineKind.text:
          buffer.writeln(line.text);
      }
    }
    return buffer.toString();
  }
}
