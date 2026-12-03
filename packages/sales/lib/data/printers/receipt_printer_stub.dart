import 'package:common/common.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/built_in_printer_status.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/repositories/receipt_printer.dart';
import 'receipt_formatter.dart';

class ReceiptPrinterStub implements ReceiptPrinter {
  @override
  Future<void> print(CompletedSaleEntity sale) async {
    final receipt = ReceiptFormatter.format(
      sale,
      store: const StoreSettings(),
      layout: ReceiptLayout.defaults(),
    );
    debugPrint('--- RECEIPT START ---\n$receipt--- RECEIPT END ---');
  }

  @override
  Future<void> openCashDrawer() async {}

  @override
  Future<BuiltInPrinterStatus> builtInPrinterStatus() async {
    return const BuiltInPrinterStatus.absent();
  }
}
