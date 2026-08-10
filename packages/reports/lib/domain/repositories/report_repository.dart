import '../entities/report_entity.dart';

abstract interface class ReportRepository {
  Future<DailySalesReportEntity> getDailySalesReport(DateTime date);

  Future<List<TopProductReportEntity>> getTopProducts({
    required DateTime from,
    required DateTime to,
    int limit = 10,
  });
}
