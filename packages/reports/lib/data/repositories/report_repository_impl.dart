import 'package:app_database/app_database.dart' as db;
import 'package:injectable/injectable.dart';

import '../../domain/entities/report_entity.dart';
import '../../domain/repositories/report_repository.dart';

@LazySingleton(as: ReportRepository)
class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._saleDao);

  final db.SaleDao _saleDao;

  @override
  Future<DailySalesReportEntity> getDailySalesReport(DateTime date) async {
    final summary = await _saleDao.getDailySummary(date);
    return DailySalesReportEntity(
      date: DateTime(date.year, date.month, date.day),
      totalAmount: summary.totalAmount,
      transactionCount: summary.transactionCount,
    );
  }

  @override
  Future<List<TopProductReportEntity>> getTopProducts({
    required DateTime from,
    required DateTime to,
    int limit = 10,
  }) async {
    final rows = await _saleDao.getTopProducts(from: from, to: to, limit: limit);
    return rows
        .map(
          (row) => TopProductReportEntity(
            productName: row.productName,
            quantitySold: row.quantitySold,
            revenue: row.revenue,
          ),
        )
        .toList();
  }
}
