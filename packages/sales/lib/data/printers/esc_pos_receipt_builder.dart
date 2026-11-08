import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

import '../../domain/entities/cart_item_entity.dart';

class EscPosReceiptBuilder {
  static Future<List<int>> build({
    required CompletedSaleEntity sale,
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

    bytes
      ..addAll(generator.text('POS MINI MART', styles: titleStyle))
      ..addAll(generator.hr())
      ..addAll(
        generator.text(
          'เลขที่: ${sale.saleId.substring(0, 8).toUpperCase()}',
          styles: thaiStyle,
        ),
      )
      ..addAll(
        generator.text(
          'วันที่: ${_formatDateTime(sale.createdAt)}',
          styles: thaiStyle,
        ),
      )
      ..addAll(generator.hr());

    for (final item in sale.items) {
      bytes
        ..addAll(generator.text(item.productName, styles: thaiStyle))
        ..addAll(
          generator.text(
            '  ${item.quantity} x ${item.unitPrice.toStringAsFixed(2)}'
            ' = ${item.subtotal.toStringAsFixed(2)}',
            styles: thaiStyle,
          ),
        );
    }

    bytes
      ..addAll(generator.hr())
      ..addAll(
        generator.text(
          'รวม: ${sale.totalAmount.toStringAsFixed(2)}',
          styles: boldStyle,
        ),
      )
      ..addAll(
        generator.text(
          'ช่องทาง: ${sale.paymentMethod.label}',
          styles: thaiStyle,
        ),
      )
      ..addAll(
        generator.text(
          'รับเงิน: ${sale.cashReceived.toStringAsFixed(2)}',
          styles: thaiStyle,
        ),
      );
    if (sale.paymentMethod.recordsChange) {
      bytes.addAll(
        generator.text(
          'เงินทอน: ${sale.changeAmount.toStringAsFixed(2)}',
          styles: thaiStyle,
        ),
      );
    }
    bytes
      ..addAll(generator.hr())
      ..addAll(generator.text('ขอบคุณที่ใช้บริการ', styles: centerStyle))
      ..addAll(generator.feed(2))
      ..addAll(generator.cut());

    return bytes;
  }

  static String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$day/$month/${dateTime.year} $hour:$minute';
  }
}
