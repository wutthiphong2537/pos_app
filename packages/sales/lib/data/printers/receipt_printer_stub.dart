import 'package:flutter/foundation.dart';

import '../../domain/entities/cart_item_entity.dart';
import '../../domain/repositories/receipt_printer.dart';
import 'receipt_formatter.dart';

class ReceiptPrinterStub implements ReceiptPrinter {
  @override
  Future<void> print(CompletedSaleEntity sale) async {
    final receipt = ReceiptFormatter.format(sale);
    debugPrint('--- RECEIPT START ---\n$receipt--- RECEIPT END ---');
  }
}
