import '../manual_discount/manual_discount_engine.dart';
import '../promotions/promotion_engine.dart';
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
    this.categoryId,
    this.imageLocalPath,
    this.imageUrl,
    this.manualDiscountKind = ManualDiscountKind.none,
    this.manualDiscountValue = 0,
    this.manualDiscountReason,
  });

  final String productId;
  final String productName;
  final String? barcode;
  final String unit;
  final String? categoryId;
  final double unitPrice;
  final int quantity;
  final int availableStock;
  final String? imageLocalPath;
  final String? imageUrl;
  final ManualDiscountKind manualDiscountKind;
  final double manualDiscountValue;
  final String? manualDiscountReason;

  double get subtotal => unitPrice * quantity;

  CartItemEntity copyWith({
    int? quantity,
    ManualDiscountKind? manualDiscountKind,
    double? manualDiscountValue,
    String? manualDiscountReason,
    bool clearManualDiscount = false,
  }) {
    return CartItemEntity(
      productId: productId,
      productName: productName,
      barcode: barcode,
      unit: unit,
      categoryId: categoryId,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
      availableStock: availableStock,
      imageLocalPath: imageLocalPath,
      imageUrl: imageUrl,
      manualDiscountKind: clearManualDiscount
          ? ManualDiscountKind.none
          : (manualDiscountKind ?? this.manualDiscountKind),
      manualDiscountValue: clearManualDiscount
          ? 0
          : (manualDiscountValue ?? this.manualDiscountValue),
      manualDiscountReason: clearManualDiscount
          ? null
          : (manualDiscountReason ?? this.manualDiscountReason),
    );
  }
}

class ManualDiscountCheckout {
  const ManualDiscountCheckout({
    this.billKind = ManualDiscountKind.none,
    this.billValue = 0,
    this.billReason,
    this.approvedByUid,
    this.approvedByName,
  });

  final ManualDiscountKind billKind;
  final double billValue;
  final String? billReason;
  final String? approvedByUid;
  final String? approvedByName;
}

class SaleReceiptItemEntity {
  const SaleReceiptItemEntity({
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
    this.barcode,
    this.unit = 'ชิ้น',
    this.manualDiscount = 0,
    this.manualDiscountReason,
  });

  final String productName;
  final String? barcode;
  final String unit;
  final double unitPrice;
  final int quantity;
  final double subtotal;
  final double manualDiscount;
  final String? manualDiscountReason;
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
    this.subtotalAmount,
    this.promoDiscount = 0,
    this.couponDiscount = 0,
    this.couponCode,
    this.couponName,
    this.pointsDiscount = 0,
    this.appliedPromotions = const [],
    this.lineManualDiscount = 0,
    this.billManualDiscount = 0,
    this.manualDiscount = 0,
    this.billManualDiscountReason,
    this.manualDiscountApprovedByName,
    this.cashierName = '',
    this.customerCode,
    this.customerName,
  });

  final String saleId;
  final double totalAmount;
  final double cashReceived;
  final double changeAmount;
  final PaymentMethod paymentMethod;
  final List<SaleReceiptItemEntity> items;
  final DateTime createdAt;
  final double? subtotalAmount;
  final double promoDiscount;
  final double couponDiscount;
  final String? couponCode;
  final String? couponName;
  final double pointsDiscount;
  final List<AppliedPromotion> appliedPromotions;
  final double lineManualDiscount;
  final double billManualDiscount;
  final double manualDiscount;
  final String? billManualDiscountReason;
  final String? manualDiscountApprovedByName;
  final String cashierName;
  final String? customerCode;
  final String? customerName;

  static CompletedSaleEntity sample() {
    return CompletedSaleEntity(
      saleId: 'test-receipt',
      totalAmount: 100,
      cashReceived: 100,
      changeAmount: 0,
      paymentMethod: PaymentMethod.cash,
      createdAt: DateTime.now(),
      cashierName: 'แคชเชียร์',
      customerCode: 'CU000001',
      customerName: 'สมหญิง',
      items: const [
        SaleReceiptItemEntity(
          productName: 'ทดสอบพิมพ์ใบเสร็จ',
          barcode: '8850001',
          unit: 'ชิ้น',
          unitPrice: 50,
          quantity: 2,
          subtotal: 100,
        ),
      ],
    );
  }
}
