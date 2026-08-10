import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/cart_item_entity.dart';
import '../repositories/sale_repository.dart';

class CompleteSaleParams {
  const CompleteSaleParams({
    required this.items,
    required this.cashReceived,
  });

  final List<CartItemEntity> items;
  final double cashReceived;
}

@injectable
class CompleteSaleUseCase extends BaseUseCase<CompleteSaleParams, CompletedSaleEntity> {
  CompleteSaleUseCase(this._repository);

  final SaleRepository _repository;

  @override
  Future<CompletedSaleEntity> call(CompleteSaleParams params) {
    return _repository.completeSale(
      items: params.items,
      cashReceived: params.cashReceived,
    );
  }
}
