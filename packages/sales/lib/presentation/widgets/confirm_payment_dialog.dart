import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class ConfirmPaymentDialog extends StatelessWidget {
  const ConfirmPaymentDialog({
    super.key,
    required this.title,
    required this.totalAmount,
  });

  final String title;
  final double totalAmount;

  static Future<bool> show({
    required BuildContext context,
    required String title,
    required double totalAmount,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmPaymentDialog(
        title: title,
        totalAmount: totalAmount,
      ),
    );
    return confirmed == true;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(title, style: AppTypography.headingH4),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ยอดชำระ',
            style: AppTypography.bodyM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.xs.h),
          Text(
            '฿${totalAmount.toStringAsFixed(2)}',
            style: AppTypography.displayTitle.copyWith(
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: AppSpacing.md.h),
          Text(
            'กดยืนยันเมื่อรับชำระครบแล้ว',
            style: AppTypography.bodyM,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('ยกเลิก'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('ยืนยันรับเงิน'),
        ),
      ],
    );
  }
}
