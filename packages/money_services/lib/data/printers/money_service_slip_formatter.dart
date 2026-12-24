import 'package:common/common.dart';
import 'package:intl/intl.dart';
import 'package:sales/data/printers/receipt_block_renderer.dart';

import '../../domain/entities/money_service_order.dart';
import '../../domain/entities/money_service_type.dart';

abstract final class MoneyServiceSlipFormatter {
  static final _money = NumberFormat('#,##0.00', 'th_TH');
  static final _dateTime = DateFormat('dd/MM/yyyy HH:mm', 'th_TH');

  static List<ReceiptPrintLine> renderLines({
    required MoneyServiceOrder order,
    required StoreSettings store,
    ReceiptLayout layout = const ReceiptLayout(),
    int paperWidthMm = 58,
  }) {
    final isTransfer = order.type != MoneyServiceType.topup;
    final blocks = isTransfer
        ? layout.effectiveTransferBlocks
        : layout.effectiveMoneyServiceBlocks;
    final cols = paperWidthMm >= 80 ? 48 : 30;
    final storeName =
        store.storeName.trim().isEmpty ? 'ร้านค้า' : store.storeName.trim();
    final lines = <ReceiptPrintLine>[];

    String applyVars(String raw) => raw
        .replaceAll('{{storeName}}', storeName)
        .replaceAll('{{saleNo}}', order.orderNo)
        .replaceAll('{{cashier}}', order.cashierName);

    for (final block in blocks) {
      if (!block.visible) continue;

      ReceiptPrintLine line(
        String text, {
        ReceiptPrintLineKind kind = ReceiptPrintLineKind.text,
        String? align,
        double? fontScale,
        bool? bold,
      }) => ReceiptPrintLine(
        text: text,
        kind: kind,
        align: align ?? block.align,
        fontScale: fontScale ?? block.fontScale,
        bold: bold ?? block.bold,
      );

      switch (block.type) {
        case 'storeHeader':
          lines.add(line(storeName));
          if (block.boolProp('showBranch', fallback: false) &&
              store.branchLabel.trim().isNotEmpty) {
            lines.add(
              line(store.branchLabel.trim(), fontScale: 0.9, bold: false),
            );
          }
          if (block.boolProp('showAddress', fallback: false) &&
              store.address.trim().isNotEmpty) {
            lines.add(line(store.address.trim(), fontScale: 0.9, bold: false));
          }
          if (block.boolProp('showPhone', fallback: false) &&
              store.phone.trim().isNotEmpty) {
            lines.add(line(store.phone.trim(), fontScale: 0.9, bold: false));
          }
          if (block.boolProp('showTaxId', fallback: false) &&
              store.taxId.trim().isNotEmpty) {
            lines.add(
              line(
                'TAX ID: ${store.taxId.trim()}',
                fontScale: 0.9,
                bold: false,
              ),
            );
          }

        case 'documentTitle':
          final title = block.stringProp('label').trim();
          lines.add(
            line(title.isEmpty ? layout.label('documentTitle') : title),
          );

        case 'headerText':
          final content = block
              .stringProp('content', fallback: layout.headerText)
              .trim();
          if (content.isNotEmpty) {
            lines.add(line(applyVars(content)));
          }

        case 'msOrderMeta':
          if (block.boolProp('showOrderNo')) {
            lines.add(line(order.orderNo));
          }
          if (block.boolProp('showDate')) {
            lines.add(line(_dateTime.format(order.createdAt)));
          }
          if (block.boolProp('showCashier')) {
            lines.add(line('${layout.label('cashier')}: ${order.cashierName}'));
          }

        case 'msServiceSummary':
          lines
            ..add(line('${layout.label('serviceType')}: ${order.typeLabel}'))
            ..add(
              line(
                '${layout.label('principal')}: ${_money.format(order.principalBaht)}',
              ),
            );
          if (order.feeDiscountSatang > 0) {
            lines
              ..add(
                line(
                  '${layout.label('fee')}: ${_money.format(order.baseFeeBaht)}',
                ),
              )
              ..add(
                line('ลดค่าบริการ: -${_money.format(order.feeDiscountBaht)}'),
              )
              ..add(line('ค่าบริการสุทธิ: ${_money.format(order.feeBaht)}'));
          } else {
            lines.add(
              line('${layout.label('fee')}: ${_money.format(order.feeBaht)}'),
            );
          }
          lines.add(
            line(
              '${layout.label('total')}: ${_money.format(order.totalBaht)}',
              bold: true,
            ),
          );
          if (block.boolProp('showPaymentMethod')) {
            lines.add(line('${layout.label('payment')}: เงินสด'));
          }

        case 'msTopupDetail':
          final phone = order.phone?.trim();
          if (block.boolProp('showPhone') && phone != null && phone.isNotEmpty) {
            lines.add(line('${layout.label('phone')}: $phone'));
          }
          final carrier = order.carrierName?.trim();
          if (block.boolProp('showCarrier') &&
              carrier != null &&
              carrier.isNotEmpty) {
            lines.add(line('${layout.label('carrier')}: $carrier'));
          }

        case 'msTransferDetail':
          final bankName = order.bankName?.trim();
          if (block.boolProp('showBankName') &&
              bankName != null &&
              bankName.isNotEmpty) {
            lines.add(line('${layout.label('bankName')}: $bankName'));
          }
          final bankAccount = order.bankAccountNumber?.trim();
          if (block.boolProp('showBankAccount') &&
              bankAccount != null &&
              bankAccount.isNotEmpty) {
            lines.add(line('${layout.label('bankAccount')}: $bankAccount'));
          }

        case 'msNote':
          final note = order.note.trim();
          if (note.isNotEmpty) {
            lines.add(line('${layout.label('note')}: $note'));
          }

        case 'billBarcode':
          lines.add(
            line(
              order.orderNo,
              kind: ReceiptPrintLineKind.barcode,
              align: 'center',
            ),
          );

        case 'footerText':
          final raw = block
              .stringProp('content', fallback: layout.footerText)
              .trim();
          final footer = raw.isEmpty ? layout.label('thanks') : raw;
          lines.add(line(applyVars(footer)));

        case 'qr':
          final payload = block
              .stringProp('payload', fallback: layout.qrPayload)
              .trim();
          if (payload.isNotEmpty) {
            lines.add(
              line(payload, kind: ReceiptPrintLineKind.qr, align: 'center'),
            );
          }

        case 'text':
          final content = block.stringProp('content').trim();
          if (content.isNotEmpty) {
            lines.add(line(applyVars(content)));
          }

        case 'divider':
          final style = block.stringProp('style', fallback: '-');
          final ch = style.isEmpty ? '-' : style[0];
          lines.add(
            line(
              ch * cols,
              kind: ReceiptPrintLineKind.rule,
              align: 'center',
            ),
          );

        case 'spacer':
          final count = block.intProp('lines').clamp(1, 4);
          for (var i = 0; i < count; i++) {
            lines.add(line('', kind: ReceiptPrintLineKind.feed));
          }
      }
    }

    return lines;
  }

  static String format({
    required MoneyServiceOrder order,
    required String storeName,
    ReceiptLayout layout = const ReceiptLayout(),
  }) {
    final lines = renderLines(
      order: order,
      store: StoreSettings(storeName: storeName),
      layout: layout,
    );
    final buffer = StringBuffer();
    for (final line in lines) {
      switch (line.kind) {
        case ReceiptPrintLineKind.feed:
          buffer.writeln();
        case ReceiptPrintLineKind.qr:
          buffer.writeln('QR: ${line.text}');
        case ReceiptPrintLineKind.barcode:
          buffer.writeln('*${line.text}*');
        case ReceiptPrintLineKind.rule:
        case ReceiptPrintLineKind.text:
          buffer.writeln(line.text);
      }
    }
    return buffer.toString();
  }
}
