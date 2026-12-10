import 'package:common/common.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/money_service_order.dart';

abstract final class MoneyServiceSlipFormatter {
  static final _money = NumberFormat('#,##0.00', 'th_TH');
  static final _dateTime = DateFormat('dd/MM/yyyy HH:mm', 'th_TH');

  static String format({
    required MoneyServiceOrder order,
    required String storeName,
    ReceiptLayout layout = const ReceiptLayout(),
  }) {
    final buffer = StringBuffer()
      ..writeln(layout.label('documentTitle'))
      ..writeln(storeName.trim().isEmpty ? 'ร้านค้า' : storeName.trim());

    final header = layout.headerText.trim();
    if (header.isNotEmpty) {
      buffer.writeln(header);
    }

    buffer
      ..writeln(order.orderNo)
      ..writeln(_dateTime.format(order.createdAt))
      ..writeln('------------------------------')
      ..writeln('${layout.label('serviceType')}: ${order.typeLabel}')
      ..writeln(
        '${layout.label('principal')}: ${_money.format(order.principalBaht)}',
      );
    if (order.feeDiscountSatang > 0) {
      buffer
        ..writeln(
          '${layout.label('fee')}: ${_money.format(order.baseFeeBaht)}',
        )
        ..writeln(
          'ลดค่าบริการ: -${_money.format(order.feeDiscountBaht)}',
        )
        ..writeln(
          'ค่าบริการสุทธิ: ${_money.format(order.feeBaht)}',
        );
    } else {
      buffer.writeln('${layout.label('fee')}: ${_money.format(order.feeBaht)}');
    }
    buffer.writeln(
      '${layout.label('total')}: ${_money.format(order.totalBaht)}',
    );

    if (layout.showPaymentMethod) {
      buffer.writeln('${layout.label('payment')}: เงินสด');
    }

    final phone = order.phone?.trim();
    if (phone != null && phone.isNotEmpty) {
      buffer.writeln('${layout.label('phone')}: $phone');
    }
    final carrier = order.carrierName?.trim();
    if (carrier != null && carrier.isNotEmpty) {
      buffer.writeln('${layout.label('carrier')}: $carrier');
    }
    final bankName = order.bankName?.trim();
    if (bankName != null && bankName.isNotEmpty) {
      buffer.writeln('${layout.label('bankName')}: $bankName');
    }
    final bankAccount = order.bankAccountNumber?.trim();
    if (bankAccount != null && bankAccount.isNotEmpty) {
      buffer.writeln('${layout.label('bankAccount')}: $bankAccount');
    }
    final note = order.note.trim();
    if (note.isNotEmpty) {
      buffer.writeln('${layout.label('note')}: $note');
    }
    if (layout.showCashier) {
      buffer.writeln('${layout.label('cashier')}: ${order.cashierName}');
    }
    if (layout.showBillBarcode) {
      buffer.writeln('*${order.orderNo}*');
    }

    buffer.writeln('------------------------------');
    final footer = layout.footerText.trim().isNotEmpty
        ? layout.footerText.trim()
        : layout.label('thanks');
    buffer.writeln(footer);
    final qr = layout.qrPayload.trim();
    if (qr.isNotEmpty) {
      buffer.writeln('QR: $qr');
    }
    return buffer.toString();
  }
}
