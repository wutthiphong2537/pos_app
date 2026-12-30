import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/member_sale_entity.dart';
import '../../domain/payment_method_label.dart';

class MemberSaleDialog extends StatelessWidget {
  const MemberSaleDialog({required this.sale, super.key});

  final MemberSaleEntity sale;

  static Future<void> show(BuildContext context, MemberSaleEntity sale) {
    return showDialog<void>(
      context: context,
      builder: (_) => MemberSaleDialog(sale: sale),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('บิล ${sale.billLabel}'),
      content: SizedBox(
        width: 480.w,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${sale.createdAt.toThaiDateTimeRow()} · ${paymentMethodLabel(sale.paymentMethod)} · ${sale.isCompleted ? 'ชำระแล้ว' : 'ยกเลิกแล้ว'}',
                style: AppTypography.bodyS,
              ),
              SizedBox(height: AppSpacing.md.h),
              if (sale.items.isEmpty)
                Text('ไม่มีรายการสินค้า', style: AppTypography.bodyS)
              else
                ...sale.items.map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.xs.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.productName} × ${item.quantity}',
                            style: AppTypography.bodyM,
                          ),
                        ),
                        Text(
                          '฿${item.subtotal.toStringAsFixed(2)}',
                          style: AppTypography.bodyM,
                        ),
                      ],
                    ),
                  ),
                ),
              const Divider(),
              _AmountRow(label: 'ยอดก่อนลด', amount: sale.subtotalAmount),
              if (sale.promoDiscount > 0)
                _AmountRow(label: 'โปรโมชัน', amount: -sale.promoDiscount),
              if (sale.couponDiscount > 0)
                _AmountRow(
                  label: sale.couponName?.trim().isNotEmpty == true
                      ? 'คูปอง ${sale.couponName}'
                      : 'คูปอง',
                  amount: -sale.couponDiscount,
                ),
              if (sale.manualDiscount > 0)
                _AmountRow(label: 'ลดมือ', amount: -sale.manualDiscount),
              if (sale.pointsDiscount > 0)
                _AmountRow(label: 'ใช้แต้ม', amount: -sale.pointsDiscount),
              _AmountRow(
                label: 'ยอดสุทธิ',
                amount: sale.totalAmount,
                emphasize: true,
              ),
              if (sale.pointsEarned > 0 || sale.pointsRedeemed > 0)
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.sm.h),
                  child: Text(
                    'ได้แต้ม ${sale.pointsEarned} · ใช้แต้ม ${sale.pointsRedeemed}',
                    style: AppTypography.bodyS,
                  ),
                ),
            ],
          ),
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
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    this.emphasize = false,
  });

  final String label;
  final double amount;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize ? AppTypography.headingH4 : AppTypography.bodyM;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.xs.h),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text('฿${amount.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}
