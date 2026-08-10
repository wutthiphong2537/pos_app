import '../../domain/entities/cart_item_entity.dart';

class ReceiptFormatter {
  static String format(CompletedSaleEntity sale) {
    final date = _formatDateTime(sale.createdAt);
    final buffer = StringBuffer()
      ..writeln('POS MINI MART')
      ..writeln('------------------------------')
      ..writeln('เลขที่: ${sale.saleId.substring(0, 8).toUpperCase()}')
      ..writeln('วันที่: $date')
      ..writeln('------------------------------');

    for (final item in sale.items) {
      buffer
        ..writeln(item.productName)
        ..writeln(
          '  ${item.quantity} x ${item.unitPrice.toStringAsFixed(2)}'
          ' = ${item.subtotal.toStringAsFixed(2)}',
        );
    }

    buffer
      ..writeln('------------------------------')
      ..writeln('รวม: ${sale.totalAmount.toStringAsFixed(2)}')
      ..writeln('รับเงิน: ${sale.cashReceived.toStringAsFixed(2)}')
      ..writeln('เงินทอน: ${sale.changeAmount.toStringAsFixed(2)}')
      ..writeln('------------------------------')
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
