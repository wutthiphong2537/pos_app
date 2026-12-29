import 'package:common/common.dart';

import '../../domain/entities/cart_item_entity.dart';

enum ReceiptPrintLineKind { text, rule, barcode, qr, feed }

class ReceiptPrintLine {
  const ReceiptPrintLine({
    required this.text,
    this.kind = ReceiptPrintLineKind.text,
    this.align = 'left',
    this.fontScale = 1.0,
    this.bold = false,
  });

  final String text;
  final ReceiptPrintLineKind kind;
  final String align;
  final double fontScale;
  final bool bold;
}

class ReceiptBlockRenderer {
  static List<ReceiptPrintLine> render(
    CompletedSaleEntity sale, {
    required StoreSettings store,
    required ReceiptLayout layout,
    int paperWidthMm = 58,
  }) {
    final cols = paperWidthMm >= 80 ? 48 : 30;
    final saleNo = sale.saleId
        .substring(0, sale.saleId.length.clamp(0, 8))
        .toUpperCase();
    final date = _formatDateTime(sale.createdAt);
    final lines = <ReceiptPrintLine>[];

    String applyVars(String raw) => raw
        .replaceAll('{{storeName}}', store.storeName)
        .replaceAll('{{saleNo}}', saleNo)
        .replaceAll('{{cashier}}', sale.cashierName.trim())
        .replaceAll('{{customer}}', sale.customerName?.trim() ?? '')
        .replaceAll('{{customerCode}}', sale.customerCode?.trim() ?? '');

    for (final block in layout.effectiveSaleBlocks) {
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
          lines.add(line(store.storeName));
          if (block.boolProp('showBranch') &&
              store.branchLabel.trim().isNotEmpty) {
            lines.add(
              line(store.branchLabel.trim(), fontScale: 0.9, bold: false),
            );
          }
          if (block.boolProp('showAddress') &&
              store.address.trim().isNotEmpty) {
            lines.add(line(store.address.trim(), fontScale: 0.9, bold: false));
          }
          if (block.boolProp('showPhone') && store.phone.trim().isNotEmpty) {
            lines.add(line(store.phone.trim(), fontScale: 0.9, bold: false));
          }
          if (block.boolProp('showTaxId') && store.taxId.trim().isNotEmpty) {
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

        case 'billMeta':
          if (block.boolProp('showSaleNo')) {
            lines.add(line('${layout.label('saleNo')}: $saleNo'));
          }
          if (block.boolProp('showDate')) {
            lines.add(line('${layout.label('date')}: $date'));
          }
          final cashier = sale.cashierName.trim();
          if (block.boolProp('showCashier') && cashier.isNotEmpty) {
            lines.add(line('${layout.label('cashier')}: $cashier'));
          }
          final memberName = sale.customerName?.trim() ?? '';
          final memberCode = sale.customerCode?.trim() ?? '';
          if (block.boolProp('showMember') && memberName.isNotEmpty) {
            lines.add(line('${layout.label('member')}: $memberName'));
          }
          if (block.boolProp('showMemberCode') && memberCode.isNotEmpty) {
            lines.add(line('${layout.label('memberCode')}: $memberCode'));
          }

        case 'items':
          final fullName = block.boolProp('showFullProductName');
          final showSku = block.boolProp('showProductCode', fallback: false);
          final showUnit = block.boolProp('showUnit');
          final maxLen = paperWidthMm >= 80 ? 28 : 20;
          for (final item in sale.items) {
            final name = fullName
                ? item.productName
                : _truncate(item.productName, maxLen);
            final code = item.barcode?.trim() ?? '';
            final unit = item.unit.trim();
            lines
              ..add(line(showSku && code.isNotEmpty ? '$code $name' : name))
              ..add(
                line(
                  '  ${item.quantity}${showUnit && unit.isNotEmpty ? ' $unit' : ''}'
                  ' x ${item.unitPrice.toStringAsFixed(2)}'
                  ' = ${item.subtotal.toStringAsFixed(2)}',
                ),
              );
            if (item.manualDiscount > 0) {
              final reason =
                  item.manualDiscountReason == null ||
                      item.manualDiscountReason!.isEmpty
                  ? ''
                  : ' (${item.manualDiscountReason})';
              lines.add(
                line(
                  '  ลดมือ: -${item.manualDiscount.toStringAsFixed(2)}$reason',
                ),
              );
            }
          }

        case 'itemSummary':
          final pieces = sale.items.fold<int>(0, (sum, i) => sum + i.quantity);
          lines.add(
            line(
              '${layout.label('itemSummary')}: ${sale.items.length} / $pieces',
            ),
          );

        case 'discounts':
          if (sale.promoDiscount > 0 ||
              sale.couponDiscount > 0 ||
              sale.manualDiscount > 0 ||
              sale.pointsDiscount > 0) {
            if (sale.subtotalAmount != null) {
              lines.add(
                line('รวม: ${sale.subtotalAmount!.toStringAsFixed(2)}'),
              );
            }
            for (final promo in sale.appliedPromotions) {
              lines.add(
                line(
                  '${promo.name}: -${promo.discountBaht.toStringAsFixed(2)}',
                ),
              );
            }
            if (sale.appliedPromotions.isEmpty && sale.promoDiscount > 0) {
              lines.add(
                line('ส่วนลดโปร: -${sale.promoDiscount.toStringAsFixed(2)}'),
              );
            }
            if (sale.couponDiscount > 0) {
              final couponLabel =
                  sale.couponName == null || sale.couponName!.isEmpty
                  ? 'คูปอง'
                  : 'คูปอง ${sale.couponName}';
              lines.add(
                line(
                  '$couponLabel: -${sale.couponDiscount.toStringAsFixed(2)}',
                ),
              );
            }
            if (sale.lineManualDiscount > 0) {
              lines.add(
                line(
                  'ลดมือรายชิ้น: -${sale.lineManualDiscount.toStringAsFixed(2)}',
                ),
              );
            }
            if (sale.billManualDiscount > 0) {
              final reason =
                  sale.billManualDiscountReason == null ||
                      sale.billManualDiscountReason!.isEmpty
                  ? ''
                  : ' (${sale.billManualDiscountReason})';
              lines.add(
                line(
                  'ลดมือท้ายบิล: -${sale.billManualDiscount.toStringAsFixed(2)}$reason',
                ),
              );
            }
            if (sale.manualDiscountApprovedByName != null &&
                sale.manualDiscountApprovedByName!.isNotEmpty) {
              lines.add(
                line('อนุมัติโดย: ${sale.manualDiscountApprovedByName}'),
              );
            }
            if (sale.pointsDiscount > 0) {
              lines.add(
                line('ส่วนลดแต้ม: -${sale.pointsDiscount.toStringAsFixed(2)}'),
              );
            }
          }

        case 'totals':
          lines.add(
            line(
              '${layout.label('total')}: ${sale.totalAmount.toStringAsFixed(2)}',
            ),
          );
          if (block.boolProp('showVatBreakdown', fallback: false)) {
            final vat = sale.totalAmount * 7 / 107;
            lines.add(
              line(
                'VAT 7%: ${vat.toStringAsFixed(2)}',
                fontScale: 0.9,
                bold: false,
              ),
            );
          }

        case 'payment':
          if (block.boolProp('showPaymentMethod')) {
            lines.add(
              line('${layout.label('payment')}: ${sale.paymentMethod.label}'),
            );
          }
          if (block.boolProp('showReceived')) {
            lines.add(
              line(
                '${layout.label('received')}: ${sale.cashReceived.toStringAsFixed(2)}',
              ),
            );
          }
          if (block.boolProp('showChange') &&
              sale.paymentMethod.recordsChange) {
            lines.add(
              line(
                '${layout.label('change')}: ${sale.changeAmount.toStringAsFixed(2)}',
              ),
            );
          }

        case 'footerText':
          for (final laundryLine in sale.laundrySummary) {
            lines.add(line(laundryLine));
          }
          final raw = block
              .stringProp('content', fallback: layout.footerText)
              .trim();
          final footer = raw.isEmpty ? layout.label('thanks') : raw;
          lines.add(line(applyVars(footer)));

        case 'billBarcode':
          lines.add(
            line(saleNo, kind: ReceiptPrintLineKind.barcode, align: 'center'),
          );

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
            line(ch * cols, kind: ReceiptPrintLineKind.rule, align: 'center'),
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

  static String _truncate(String value, int max) =>
      value.length <= max ? value : '${value.substring(0, max - 1)}…';

  static String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$day/$month/${dateTime.year} $hour:$minute';
  }
}
