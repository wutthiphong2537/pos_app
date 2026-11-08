import '../../domain/entities/cart_item_entity.dart';

class ReceiptFormatter {
  static String format(CompletedSaleEntity sale, {int paperWidthMm = 58}) {
    final rule = paperWidthMm >= 80
        ? '------------------------------------------------'
        : '------------------------------';
    final date = _formatDateTime(sale.createdAt);
    final buffer = StringBuffer()
      ..writeln('POS MINI MART')
      ..writeln(rule)
      ..writeln('เลขที่: ${sale.saleId.substring(0, 8).toUpperCase()}')
      ..writeln('วันที่: $date')
      ..writeln(rule);

    for (final item in sale.items) {
      buffer
        ..writeln(item.productName)
        ..writeln(
          '  ${item.quantity} x ${item.unitPrice.toStringAsFixed(2)}'
          ' = ${item.subtotal.toStringAsFixed(2)}',
        );
    }

    buffer
      ..writeln(rule)
      ..writeln('รวม: ${sale.totalAmount.toStringAsFixed(2)}')
      ..writeln('ช่องทาง: ${sale.paymentMethod.label}')
      ..writeln('รับเงิน: ${sale.cashReceived.toStringAsFixed(2)}');
    if (sale.paymentMethod.recordsChange) {
      buffer.writeln('เงินทอน: ${sale.changeAmount.toStringAsFixed(2)}');
    }
    buffer
      ..writeln(rule)
      ..writeln('ขอบคุณที่ใช้บริการ');

    return buffer.toString();
  }

  static String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$day/$month/${dateTime.year} $hour:$minute';
  }
}
