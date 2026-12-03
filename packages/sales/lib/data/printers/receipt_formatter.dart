import 'package:common/common.dart';

import '../../domain/entities/cart_item_entity.dart';

class ReceiptFormatter {
  static String format(
    CompletedSaleEntity sale, {
    required StoreSettings store,
    required ReceiptLayout layout,
    int paperWidthMm = 58,
  }) {
    final rule = paperWidthMm >= 80
        ? '------------------------------------------------'
        : '------------------------------';
    final date = _formatDateTime(sale.createdAt);
    final buffer = StringBuffer()
      ..writeln(store.storeName)
      ..writeln(layout.label('documentTitle'));

    if (store.branchLabel.trim().isNotEmpty) {
      buffer.writeln(store.branchLabel);
    }
    if (store.address.trim().isNotEmpty) {
      buffer.writeln(store.address);
    }
    if (store.phone.trim().isNotEmpty) {
      buffer.writeln(store.phone);
    }
    if (store.taxId.trim().isNotEmpty) {
      buffer.writeln('TAX ID: ${store.taxId}');
    }
    if (layout.headerText.trim().isNotEmpty) {
      buffer.writeln(layout.headerText.trim());
    }

    buffer
      ..writeln(rule)
      ..writeln(
        '${layout.label('saleNo')}: '
        '${sale.saleId.substring(0, sale.saleId.length.clamp(0, 8)).toUpperCase()}',
      )
      ..writeln('${layout.label('date')}: $date')
      ..writeln(rule);

    for (final item in sale.items) {
      final name = layout.showFullProductName
          ? item.productName
          : _truncate(item.productName, paperWidthMm >= 80 ? 28 : 20);
      buffer
        ..writeln(name)
        ..writeln(
          '  ${item.quantity} x ${item.unitPrice.toStringAsFixed(2)}'
          ' = ${item.subtotal.toStringAsFixed(2)}',
        );
    }

    if (layout.showItemSummary) {
      final pieces = sale.items.fold<int>(0, (sum, i) => sum + i.quantity);
      buffer.writeln(
        '${layout.label('itemSummary')}: ${sale.items.length} / $pieces',
      );
    }

    buffer
      ..writeln(rule)
      ..writeln(
        '${layout.label('total')}: ${sale.totalAmount.toStringAsFixed(2)}',
      );
    if (layout.showPaymentMethod) {
      buffer.writeln(
        '${layout.label('payment')}: ${sale.paymentMethod.label}',
      );
    }
    buffer.writeln(
      '${layout.label('received')}: ${sale.cashReceived.toStringAsFixed(2)}',
    );
    if (layout.showChange && sale.paymentMethod.recordsChange) {
      buffer.writeln(
        '${layout.label('change')}: ${sale.changeAmount.toStringAsFixed(2)}',
      );
    }
    buffer.writeln(rule);

    final footer = layout.footerText.trim().isEmpty
        ? layout.label('thanks')
        : layout.footerText.trim();
    buffer.writeln(footer);
    if (layout.qrPayload.trim().isNotEmpty) {
      buffer.writeln('QR: ${layout.qrPayload.trim()}');
    }

    return buffer.toString();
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
