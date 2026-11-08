import 'payment_method.dart';

class CartItemEntity {
  const CartItemEntity({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.availableStock,
    this.barcode,
    this.unit = 'ชิ้น',
    this.imageLocalPath,
    this.imageUrl,
  });

  final String productId;
  final String productName;
  final String? barcode;
  final String unit;
  final double unitPrice;
  final int quantity;
  final int availableStock;
  final String? imageLocalPath;
  final String? imageUrl;

  double get subtotal => unitPrice * quantity;

  CartItemEntity copyWith({
    int? quantity,
  }) {
    return CartItemEntity(
      productId: productId,
      productName: productName,
      barcode: barcode,
      unit: unit,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
      availableStock: availableStock,
      imageLocalPath: imageLocalPath,
      imageUrl: imageUrl,
    );
  }
}

class SaleReceiptItemEntity {
  const SaleReceiptItemEntity({
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  final String productName;
  final double unitPrice;
  final int quantity;
  final double subtotal;
}

class CompletedSaleEntity {
  const CompletedSaleEntity({
    required this.saleId,
    required this.totalAmount,
    required this.cashReceived,
    required this.changeAmount,
    required this.items,
    required this.createdAt,
    this.paymentMethod = PaymentMethod.cash,
  });

  final String saleId;
  final double totalAmount;
  final double cashReceived;
  final double changeAmount;
  final PaymentMethod paymentMethod;
  final List<SaleReceiptItemEntity> items;
  final DateTime createdAt;

  static CompletedSaleEntity sample() {
    return CompletedSaleEntity(
      saleId: 'test-receipt',
      totalAmount: 100,
      cashReceived: 100,
      changeAmount: 0,
      paymentMethod: PaymentMethod.cash,
      createdAt: DateTime.now(),
      items: const [
        SaleReceiptItemEntity(
          productName: 'ทดสอบพิมพ์ใบเสร็จ',
          unitPrice: 50,
          quantity: 2,
          subtotal: 100,
        ),
      ],
    );
  }
}
