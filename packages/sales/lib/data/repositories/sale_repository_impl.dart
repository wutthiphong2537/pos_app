import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/sale_summary_entity.dart';
import '../../domain/repositories/laundry_repository.dart';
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
  SaleRepositoryImpl(
    this._localDataSource,
    this._syncService,
    this._laundryRepository,
  );

  final SaleLocalDataSource _localDataSource;
  final SyncService _syncService;
  final LaundryRepository _laundryRepository;
  final Uuid _uuid = const Uuid();

  @override
  Future<CompletedSaleEntity> completeSale({
    required List<CartItemEntity> items,
    required double amountReceived,
    required PaymentMethod paymentMethod,
    CartCustomerEntity? customer,
    int pointsToRedeem = 0,
    ManualDiscountCheckout manualDiscount = const ManualDiscountCheckout(),
    String? couponCode,
    String? saleId,
  }) async {
    final rewards = <String, int>{
      for (final item in items)
        if (item.laundryFreeQuantity > 0 &&
            (item.laundryCardProductId ?? item.productId).isNotEmpty)
          (item.laundryCardProductId ?? item.productId):
              (item.laundryFreeQuantity /
                      (item.laundryRewardQuantity < 1
                          ? 1
                          : item.laundryRewardQuantity))
                  .floor(),
    }..removeWhere((_, quantity) => quantity <= 0);
    final resolvedSaleId = saleId ?? _uuid.v4();
    var reserved = false;
    if (rewards.isNotEmpty) {
      if (customer == null) {
        throw const UnknownException(message: 'ใช้สิทธิ์ซักฟรีได้เมื่อเลือกสมาชิก');
      }
      await _laundryRepository.reserveRewards(
        saleId: resolvedSaleId,
        customerId: customer.id,
        rewards: rewards,
      );
      reserved = true;
    }
    try {
      final sale = await _localDataSource.completeSale(
        items: items,
        amountReceived: amountReceived,
        paymentMethod: paymentMethod,
        customer: customer,
        pointsToRedeem: pointsToRedeem,
        manualDiscount: manualDiscount,
        couponCode: couponCode,
        saleId: resolvedSaleId,
      );
      if (reserved || sale.laundrySummary.isNotEmpty) {
        await _syncService.pushPending(const ['sale']);
        if (customer != null) {
          await _laundryRepository.refreshCustomer(customer.id);
        }
      }
      return sale;
    } on Object {
      if (reserved) {
        try {
          await _laundryRepository.releaseRewards(resolvedSaleId);
        } on Object {
          // Recover on next sales screen open.
        }
      }
      rethrow;
    }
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
