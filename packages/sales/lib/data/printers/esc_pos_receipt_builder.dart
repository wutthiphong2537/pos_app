import 'package:common/common.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

import '../../domain/entities/cart_item_entity.dart';
import 'cp874_encoder.dart';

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
    const thaiStyle = PosStyles(codeTable: 'CP874');
    const titleStyle = PosStyles(
      codeTable: 'CP874',
      align: PosAlign.center,
      bold: true,
      height: PosTextSize.size2,
      width: PosTextSize.size2,
    );
    const boldStyle = PosStyles(codeTable: 'CP874', bold: true);
    const centerStyle = PosStyles(codeTable: 'CP874', align: PosAlign.center);
    final bytes = <int>[];

    void line(String text, {PosStyles styles = thaiStyle}) {
      bytes.addAll(_thai(generator, text, styles: styles));
    }

    line(store.storeName, styles: titleStyle);
    line(layout.label('documentTitle'), styles: centerStyle);
    if (store.branchLabel.trim().isNotEmpty) {
      line(store.branchLabel, styles: centerStyle);
    }
    if (store.address.trim().isNotEmpty) {
      line(store.address, styles: centerStyle);
    }
    if (store.phone.trim().isNotEmpty) {
      line(store.phone, styles: centerStyle);
    }
    if (store.taxId.trim().isNotEmpty) {
      line('TAX ID: ${store.taxId}', styles: centerStyle);
    }
    if (layout.headerText.trim().isNotEmpty) {
      line(layout.headerText.trim(), styles: centerStyle);
    }
    bytes.addAll(generator.hr());

    final saleNo = sale.saleId
        .substring(0, sale.saleId.length.clamp(0, 8))
        .toUpperCase();
    line('${layout.label('saleNo')}: $saleNo');
    line('${layout.label('date')}: ${_formatDateTime(sale.createdAt)}');
    bytes.addAll(generator.hr());

    for (final item in sale.items) {
      final name = layout.showFullProductName
          ? item.productName
          : _truncate(item.productName, paperWidthMm >= 80 ? 28 : 20);
      line(name);
      line(
        '  ${item.quantity} x ${item.unitPrice.toStringAsFixed(2)}'
        ' = ${item.subtotal.toStringAsFixed(2)}',
      );
    }

    if (layout.showItemSummary) {
      final pieces = sale.items.fold<int>(0, (sum, i) => sum + i.quantity);
      line('${layout.label('itemSummary')}: ${sale.items.length} / $pieces');
    }

    bytes.addAll(generator.hr());
    line(
      '${layout.label('total')}: ${sale.totalAmount.toStringAsFixed(2)}',
      styles: boldStyle,
    );
    if (layout.showPaymentMethod) {
      line('${layout.label('payment')}: ${sale.paymentMethod.label}');
    }
    line('${layout.label('received')}: ${sale.cashReceived.toStringAsFixed(2)}');
    if (layout.showChange && sale.paymentMethod.recordsChange) {
      line('${layout.label('change')}: ${sale.changeAmount.toStringAsFixed(2)}');
    }
    bytes.addAll(generator.hr());

    final footer = layout.footerText.trim().isEmpty
        ? layout.label('thanks')
        : layout.footerText.trim();
    line(footer, styles: centerStyle);

    if (layout.showBillBarcode && saleNo.length >= 2) {
      bytes.addAll(
        generator.barcode(
          Barcode.code128(saleNo.split('')),
          width: paperWidthMm >= 80 ? 3 : 2,
          height: 60,
        ),
      );
    }
    if (layout.qrPayload.trim().isNotEmpty) {
      bytes.addAll(generator.qrcode(layout.qrPayload.trim()));
    }

    final feedLines = (layout.bottomFeedPx / 24).round().clamp(1, 8);
    bytes.addAll(generator.feed(feedLines));
    if (layout.cutPaper) {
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

  static String _truncate(String value, int max) {
    if (value.length <= max) {
      return value;
    }
    return '${value.substring(0, max - 1)}…';
  }

  static String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$day/$month/${dateTime.year} $hour:$minute';
  }
}
