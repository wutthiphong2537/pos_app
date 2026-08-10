import 'package:injectable/injectable.dart';

import '../entities/report_entity.dart';
import '../repositories/report_repository.dart';

class GetDailySalesReportParams {
  const GetDailySalesReportParams({required this.date});

  final DateTime date;
}

@injectable
class GetDailySalesReportUseCase {
  GetDailySalesReportUseCase(this._repository);

  final ReportRepository _repository;

  Future<DailySalesReportEntity> call(GetDailySalesReportParams params) =>
      _repository.getDailySalesReport(params.date);
}

class GetTopProductsReportParams {
  const GetTopProductsReportParams({
    required this.from,
    required this.to,
    this.limit = 10,
  });

  final DateTime from;
  final DateTime to;
  final int limit;
}

@injectable
class GetTopProductsReportUseCase {
  GetTopProductsReportUseCase(this._repository);

  final ReportRepository _repository;

  Future<List<TopProductReportEntity>> call(GetTopProductsReportParams params) =>
      _repository.getTopProducts(
        from: params.from,
        to: params.to,
        limit: params.limit,
      );
}
