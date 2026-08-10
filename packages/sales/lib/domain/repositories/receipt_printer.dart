import '../../domain/entities/cart_item_entity.dart';

abstract interface class ReceiptPrinter {
  Future<void> print(CompletedSaleEntity sale);
}
