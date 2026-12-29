import '../entities/cart_customer_entity.dart';
import '../entities/cart_item_entity.dart';
import '../entities/payment_method.dart';
import '../entities/sale_summary_entity.dart';

abstract interface class SaleRepository {
  Future<CompletedSaleEntity> completeSale({
    required List<CartItemEntity> items,
    required double amountReceived,
    required PaymentMethod paymentMethod,
    CartCustomerEntity? customer,
    int pointsToRedeem = 0,
    ManualDiscountCheckout manualDiscount = const ManualDiscountCheckout(),
    String? couponCode,
    String? saleId,
  });

  Future<List<SaleSummaryEntity>> getRecentSales({int limit = 50});

  Future<void> voidSale(String saleId);

  Future<void> attachReceiptCoupon({
    required String saleId,
    required String code,
  });
}
