import 'package:injectable/injectable.dart';

import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/sale_summary_entity.dart';
import '../../domain/repositories/sale_repository.dart';
import '../datasources/sale/sale_local_datasource.dart';

@LazySingleton(as: SaleRepository)
class SaleRepositoryImpl implements SaleRepository {
  SaleRepositoryImpl(this._localDataSource);

  final SaleLocalDataSource _localDataSource;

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
  Future<void> voidSale(String saleId) => _localDataSource.voidSale(saleId);
}
