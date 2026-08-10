import 'package:injectable/injectable.dart';

import '../entities/sale_summary_entity.dart';
import '../repositories/sale_repository.dart';

@injectable
class GetRecentSalesUseCase {
  GetRecentSalesUseCase(this._repository);

  final SaleRepository _repository;

  Future<List<SaleSummaryEntity>> call({int limit = 50}) =>
      _repository.getRecentSales(limit: limit);
}

@injectable
class VoidSaleUseCase {
  VoidSaleUseCase(this._repository);

  final SaleRepository _repository;

  Future<void> call(String saleId) => _repository.voidSale(saleId);
}
