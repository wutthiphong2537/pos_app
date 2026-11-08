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
    const labels = {
      'cash': 'เงินสด',
      'transfer': 'โอน',
      'promptPay': 'QR PromptPay',
      'card': 'บัตร',
    };
    final methods = summary.amountByPaymentMethod.keys.toList()
      ..sort();
    return DailySalesReportEntity(
      date: DateTime(date.year, date.month, date.day),
      totalAmount: summary.totalAmount,
      transactionCount: summary.transactionCount,
      byPaymentMethod: [
        for (final method in methods)
          PaymentMethodSalesEntity(
            method: method,
            label: labels[method] ?? method,
            amount: summary.amountByPaymentMethod[method] ?? 0,
            count: summary.countByPaymentMethod[method] ?? 0,
          ),
      ],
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
