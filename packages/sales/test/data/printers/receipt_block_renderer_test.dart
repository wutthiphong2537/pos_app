import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales/data/printers/receipt_block_renderer.dart';
import 'package:sales/domain/entities/cart_item_entity.dart';

void main() {
  const layout = ReceiptLayout(
    blocks: [
      ReceiptBlock(
        id: 'billMeta',
        type: 'billMeta',
        props: {'showSaleNo': true, 'showDate': true, 'showCashier': true},
      ),
      ReceiptBlock(
        id: 'items',
        type: 'items',
        props: {
          'showFullProductName': true,
          'showProductCode': true,
          'showUnit': true,
        },
      ),
      ReceiptBlock(
        id: 'qr',
        type: 'qr',
        align: 'center',
        props: {'payload': 'https://lin.ee/6OYcTxu'},
      ),
    ],
  );

  final sale = CompletedSaleEntity(
    saleId: '6ec0d5f1-xxxx',
    totalAmount: 65,
    cashReceived: 65,
    changeAmount: 0,
    createdAt: DateTime(2026, 12, 23, 11, 3),
    cashierName: 'สมชาย',
    customerCode: 'CU000001',
    customerName: 'สมหญิง',
    items: const [
      SaleReceiptItemEntity(
        productName: 'น้ำดื่ม',
        barcode: '8850001',
        unit: 'ขวด',
        unitPrice: 65,
        quantity: 1,
        subtotal: 65,
      ),
    ],
  );

  test('prints cashier, product code, and unit from designed blocks', () {
    final lines = ReceiptBlockRenderer.render(
      sale,
      store: const StoreSettings(storeName: 'POS MINI MART'),
      layout: layout,
      paperWidthMm: 80,
    );
    final texts = lines.map((line) => line.text).toList();

    expect(texts, contains('พนักงาน: สมชาย'));
    expect(texts, contains('สมาชิก: สมหญิง'));
    expect(texts, contains('รหัสสมาชิก: CU000001'));
    expect(texts, contains('8850001 น้ำดื่ม'));
    expect(texts, contains('  1 ขวด x 65.00 = 65.00'));
  });

  test('keeps QR payload for centered print', () {
    final lines = ReceiptBlockRenderer.render(
      sale,
      store: const StoreSettings(storeName: 'POS MINI MART'),
      layout: layout,
      paperWidthMm: 80,
    );
    final qr = lines.singleWhere(
      (line) => line.kind == ReceiptPrintLineKind.qr,
    );

    expect(qr.text, 'https://lin.ee/6OYcTxu');
    expect(qr.align, 'center');
  });
}
