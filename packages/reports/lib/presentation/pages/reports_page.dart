import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/reports/reports_bloc.dart';
import '../bloc/reports/reports_event.dart';
import '../bloc/reports/reports_state.dart';
import '../../domain/entities/report_entity.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GetIt.I<ReportsBloc>()..add(const ReportsStarted()),
      child: const _ReportsView(),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'รายงาน',
                style: AppTypography.displayTitle,
              ),
              SizedBox(height: AppSpacing.lg.h),
              Expanded(
                child: BlocBuilder<ReportsBloc, ReportsState>(
                  builder: (context, state) {
                    return switch (state) {
                      ReportsInitial() || ReportsLoading() => const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ReportsFailure(:final message) => Center(
                          child: Text(message),
                        ),
                      ReportsReady(
                        :final selectedDate,
                        :final dailyReport,
                        :final topProducts,
                      ) =>
                        _ReportsContent(
                          selectedDate: selectedDate,
                          dailyReport: dailyReport,
                          topProducts: topProducts,
                        ),
                    };
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportsContent extends StatelessWidget {
  const _ReportsContent({
    required this.selectedDate,
    required this.dailyReport,
    required this.topProducts,
  });

  final DateTime selectedDate;
  final DailySalesReportEntity dailyReport;
  final List<TopProductReportEntity> topProducts;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                selectedDate.toThaiFullDate(),
                style: AppTypography.headingH4,
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null && context.mounted) {
                  context.read<ReportsBloc>().add(ReportsDateChanged(picked));
                }
              },
              icon: const Icon(Icons.calendar_today_outlined),
              label: const Text('เลือกวัน'),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md.h),
        _SummaryCard(
          title: 'ยอดขายรวม',
          value: '฿${dailyReport.totalAmount.toStringAsFixed(2)}',
          subtitle: '${dailyReport.transactionCount} รายการ',
        ),
        if (dailyReport.byPaymentMethod.isNotEmpty) ...[
          SizedBox(height: AppSpacing.lg.h),
          Text('แยกตามช่องทางชำระ', style: AppTypography.headingH4),
          SizedBox(height: AppSpacing.sm.h),
          ...dailyReport.byPaymentMethod.map(
            (item) => Card(
              margin: EdgeInsets.only(bottom: AppSpacing.sm.h),
              child: ListTile(
                title: Text(item.label),
                subtitle: Text('${item.count} รายการ'),
                trailing: Text(
                  '฿${item.amount.toStringAsFixed(2)}',
                  style: AppTypography.headingH4,
                ),
              ),
            ),
          ),
        ],
        SizedBox(height: AppSpacing.lg.h),
        Text(
          'สินค้าขายดี',
          style: AppTypography.headingH4,
        ),
        SizedBox(height: AppSpacing.sm.h),
        if (topProducts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text('ไม่มีข้อมูล')),
          )
        else
          ...topProducts.map(
            (p) => Card(
              margin: EdgeInsets.only(bottom: AppSpacing.sm.h),
              child: ListTile(
                title: Text(p.productName),
                subtitle: Text('ขาย ${p.quantitySold} ชิ้น'),
                trailing: Text(
                  '฿${p.revenue.toStringAsFixed(2)}',
                  style: AppTypography.headingH3,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypography.bodyM),
            SizedBox(height: AppSpacing.xs.h),
            Text(
              value,
              style: AppTypography.displayTitle.copyWith(
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(subtitle, style: AppTypography.bodyS),
          ],
        ),
      ),
    );
  }
}
