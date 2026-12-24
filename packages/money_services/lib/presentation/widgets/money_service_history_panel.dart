import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/money_service_order.dart';
import '../bloc/history/money_service_history_bloc.dart';
import '../bloc/history/money_service_history_event.dart';
import '../bloc/history/money_service_history_state.dart';

class MoneyServiceHistoryPanel extends StatelessWidget {
  const MoneyServiceHistoryPanel({super.key});

  static final _money = NumberFormat('#,##0.00', 'th_TH');

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MoneyServiceHistoryBloc, MoneyServiceHistoryState>(
      listenWhen: _historyListenWhen,
      listener: _onHistoryState,
      builder: (context, state) {
        return switch (state) {
          MoneyServiceHistoryLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
          MoneyServiceHistoryFailure(:final message) => Center(
              child: Text(message),
            ),
          MoneyServiceHistoryReady(
            :final orders,
            :final day,
            :final isPrinting,
          ) =>
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${day.toThaiFullDate()} · ${orders.length} ใบ',
                        style: AppTypography.bodyM.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _pickDay(context, day),
                      icon: Icon(Icons.calendar_today, size: 18.w),
                      label: const Text('เลือกวัน'),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm.h),
                Expanded(
                  child: orders.isEmpty
                      ? Center(
                          child: Text(
                            'ยังไม่มีรายการในวันนี้',
                            style: AppTypography.bodyM.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: orders.length,
                          separatorBuilder: (_, _) =>
                              SizedBox(height: AppSpacing.sm.h),
                          itemBuilder: (context, index) {
                            final order = orders[index];
                            return _HistoryTile(
                              order: order,
                              moneyFormat: _money,
                              enabled: !isPrinting,
                              onTap: () => _showDetail(context, order),
                            );
                          },
                        ),
                ),
              ],
            ),
        };
      },
    );
  }

  Future<void> _pickDay(BuildContext context, DateTime day) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null || !context.mounted) return;
    context.read<MoneyServiceHistoryBloc>().add(
          MoneyServiceHistoryDaySelected(picked),
        );
  }

  Future<void> _showDetail(
    BuildContext context,
    MoneyServiceOrder order,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
          ),
          title: Text(order.orderNo, style: AppTypography.headingH3),
          content: SizedBox(
            width: 420.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DetailRow(label: 'ประเภท', value: order.typeLabel),
                _DetailRow(
                  label: 'เวลา',
                  value: DateFormat('HH:mm', 'th_TH').format(order.createdAt),
                ),
                _DetailRow(
                  label: 'ยอดหลัก',
                  value: _money.format(order.principalBaht),
                ),
                if (order.feeDiscountSatang > 0) ...[
                  _DetailRow(
                    label: 'ค่าบริการก่อนลด',
                    value: _money.format(order.baseFeeBaht),
                  ),
                  _DetailRow(
                    label: 'ลดค่าบริการ',
                    value: '-${_money.format(order.feeDiscountBaht)}',
                  ),
                ],
                _DetailRow(
                  label: 'ค่าบริการ',
                  value: _money.format(order.feeBaht),
                ),
                _DetailRow(
                  label: 'ลูกค้าชำระ',
                  value: _money.format(order.totalBaht),
                ),
                if (order.phone != null && order.phone!.isNotEmpty)
                  _DetailRow(label: 'เบอร์โทร', value: order.phone!),
                if (order.carrierName != null && order.carrierName!.isNotEmpty)
                  _DetailRow(label: 'ค่าย', value: order.carrierName!),
                if (order.bankName != null && order.bankName!.isNotEmpty)
                  _DetailRow(label: 'ธนาคาร', value: order.bankName!),
                if (order.bankAccountNumber != null &&
                    order.bankAccountNumber!.isNotEmpty)
                  _DetailRow(
                    label: 'เลขบัญชี',
                    value: order.bankAccountNumber!,
                  ),
                if (order.note.trim().isNotEmpty)
                  _DetailRow(label: 'หมายเหตุ', value: order.note),
                _DetailRow(label: 'พนักงาน', value: order.cashierName),
                _DetailRow(
                  label: 'สถานะ',
                  value: switch (order.status) {
                    'settled' => 'ทำรายการแล้ว',
                    'voided' => 'ยกเลิก',
                    _ => 'ยืนยันแล้ว',
                  },
                ),
              ],
            ),
          ),
          actions: [
            CommonButton(
              label: 'ปิด',
              variant: CommonButtonVariant.secondary,
              expand: false,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            CommonButton(
              label: 'พิมพ์ซ้ำ',
              expand: false,
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<MoneyServiceHistoryBloc>().add(
                      MoneyServiceHistoryReprintRequested(order),
                    );
              },
            ),
          ],
        );
      },
    );
  }
}

bool _historyListenWhen(
  MoneyServiceHistoryState previous,
  MoneyServiceHistoryState current,
) {
  return current is MoneyServiceHistoryReady &&
      current.message != null &&
      (previous is! MoneyServiceHistoryReady ||
          previous.message != current.message);
}

void _onHistoryState(
  BuildContext context,
  MoneyServiceHistoryState state,
) {
  if (state is! MoneyServiceHistoryReady) return;
  final message = state.message;
  if (message == null || message.isEmpty) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
  context.read<MoneyServiceHistoryBloc>().add(
        const MoneyServiceHistoryMessageCleared(),
      );
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.order,
    required this.moneyFormat,
    required this.enabled,
    required this.onTap,
  });

  final MoneyServiceOrder order;
  final NumberFormat moneyFormat;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('HH:mm', 'th_TH').format(order.createdAt);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            border: Border.all(color: AppColors.outline),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md.w,
            vertical: AppSpacing.sm.h,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order.orderNo} · ${order.typeLabel}',
                      style: AppTypography.bodyM.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '$time · ${order.cashierName}',
                      style: AppTypography.bodyS.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    moneyFormat.format(order.totalBaht),
                    style: AppTypography.bodyM.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'ค่าบริการ ${moneyFormat.format(order.feeBaht)}',
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              SizedBox(width: AppSpacing.sm.w),
              Icon(
                Icons.chevron_right,
                color: AppColors.onSurfaceVariant,
                size: 22.w,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140.w,
            child: Text(
              label,
              style: AppTypography.bodyS.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodyM.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
