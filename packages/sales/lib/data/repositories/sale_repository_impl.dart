import 'package:app_sync/app_sync.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/sale_summary_entity.dart';
import '../../domain/repositories/sale_repository.dart';
import '../datasources/sale/sale_local_datasource.dart';

const _saleRestoreEntityTypes = [
  'sale',
  'sale_void',
  'customer_points',
  'product_stock',
  'product_batch',
  'product_stock_by_location',
  'coupon',
  'coupon_redemption',
];

@LazySingleton(as: SaleRepository)
class SaleRepositoryImpl implements SaleRepository {
  SaleRepositoryImpl(this._localDataSource, this._syncService);

  final SaleLocalDataSource _localDataSource;
  final SyncService _syncService;

  @override
  Future<CompletedSaleEntity> completeSale({
    required List<CartItemEntity> items,
    required double amountReceived,
    required PaymentMethod paymentMethod,
    CartCustomerEntity? customer,
    int pointsToRedeem = 0,
    ManualDiscountCheckout manualDiscount = const ManualDiscountCheckout(),
    String? couponCode,
  }) {
    return _localDataSource.completeSale(
      items: items,
      amountReceived: amountReceived,
      paymentMethod: paymentMethod,
      customer: customer,
      pointsToRedeem: pointsToRedeem,
      manualDiscount: manualDiscount,
      couponCode: couponCode,
    );
  }

  @override
  Future<List<SaleSummaryEntity>> getRecentSales({int limit = 50}) =>
      _localDataSource.getRecentSales(limit: limit);

  @override
  Future<void> voidSale(String saleId) async {
    await _localDataSource.voidSale(saleId);
    await _syncService.pushPending(_saleRestoreEntityTypes);
  }

  @override
  Future<void> attachReceiptCoupon({
    required String saleId,
    required String code,
  }) async {
    await _localDataSource.attachReceiptCoupon(saleId: saleId, code: code);
    await _syncService.pushPending(const ['sale', 'coupon']);
  }
}
