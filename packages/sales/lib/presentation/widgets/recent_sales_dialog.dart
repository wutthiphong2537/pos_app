import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/recent_sales/recent_sales_bloc.dart';
import '../bloc/recent_sales/recent_sales_event.dart';
import '../bloc/recent_sales/recent_sales_state.dart';

class RecentSalesDialog extends StatelessWidget {
  const RecentSalesDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) =>
            GetIt.I<RecentSalesBloc>()..add(const RecentSalesStarted()),
        child: const RecentSalesDialog(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('บิลล่าสุด'),
      content: SizedBox(
        width: 480,
        height: 420,
        child: BlocConsumer<RecentSalesBloc, RecentSalesState>(
          listener: (context, state) {
            if (state is RecentSalesReady && state.message != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message!)));
            }
          },
          builder: (context, state) => switch (state) {
            RecentSalesInitial() || RecentSalesLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            RecentSalesFailure(:final message) => Center(child: Text(message)),
            RecentSalesReady(:final sales, :final voidingSaleId) =>
              sales.isEmpty
                  ? const Center(child: Text('ยังไม่มีบิล'))
                  : ListView.separated(
                      itemCount: sales.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final sale = sales[index];
                        final isVoiding = voidingSaleId == sale.id;

                        return ListTile(
                          title: Text(
                            '฿${sale.totalAmount.toStringAsFixed(2)}',
                            style: AppTypography.headingH3,
                          ),
                          subtitle: Text(
                            '${sale.createdAt.toThaiDateTimeRow()} · ${sale.paymentMethod.label} · ${sale.itemCount} รายการ',
                          ),
                          trailing: sale.isCompleted
                              ? TextButton(
                                  onPressed: isVoiding
                                      ? null
                                      : () => _confirmVoid(context, sale.id),
                                  child: isVoiding
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text('ยกเลิก'),
                                )
                              : Text(
                                  'ยกเลิกแล้ว',
                                  style: AppTypography.bodyS.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                        );
                      },
                    ),
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ปิด'),
        ),
      ],
    );
  }

  Future<void> _confirmVoid(BuildContext context, String saleId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยกเลิกบิล'),
        content: const Text(
          'ยืนยันการยกเลิกบิลนี้? สต็อก แต้ม คูปองที่ใช้ และคูปองท้ายใบเสร็จจะถูกคืน แล้วส่งขึ้นระบบทันที',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ไม่'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ยกเลิกบิล'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<RecentSalesBloc>().add(RecentSaleVoidRequested(saleId));
    }
  }
}
