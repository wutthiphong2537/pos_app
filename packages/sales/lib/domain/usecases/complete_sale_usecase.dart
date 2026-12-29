import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/cart_customer_entity.dart';
import '../entities/cart_item_entity.dart';
import '../entities/payment_method.dart';
import '../repositories/sale_repository.dart';

class CompleteSaleParams {
  const CompleteSaleParams({
    required this.items,
    required this.amountReceived,
    required this.paymentMethod,
    this.customer,
    this.pointsToRedeem = 0,
    this.manualDiscount = const ManualDiscountCheckout(),
    this.couponCode,
    this.saleId,
  });

  final List<CartItemEntity> items;
  final double amountReceived;
  final PaymentMethod paymentMethod;
  final CartCustomerEntity? customer;
  final int pointsToRedeem;
  final ManualDiscountCheckout manualDiscount;
  final String? couponCode;
  final String? saleId;
}

@injectable
class CompleteSaleUseCase
    extends BaseUseCase<CompleteSaleParams, CompletedSaleEntity> {
  CompleteSaleUseCase(this._repository);

  final SaleRepository _repository;

  @override
  Future<CompletedSaleEntity> call(CompleteSaleParams params) {
    return _repository.completeSale(
      items: params.items,
      amountReceived: params.amountReceived,
      paymentMethod: params.paymentMethod,
      customer: params.customer,
      pointsToRedeem: params.pointsToRedeem,
      manualDiscount: params.manualDiscount,
      couponCode: params.couponCode,
      saleId: params.saleId,
    );
  }
}
