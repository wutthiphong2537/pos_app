import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../domain/promptpay/prompt_pay_qr_payload.dart';

class PromptPayQrDialog extends StatelessWidget {
  const PromptPayQrDialog({
    super.key,
    required this.totalAmount,
    required this.promptPayId,
  });

  final double totalAmount;
  final String promptPayId;

  static Future<bool> show({
    required BuildContext context,
    required double totalAmount,
    required String promptPayId,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => PromptPayQrDialog(
        totalAmount: totalAmount,
        promptPayId: promptPayId,
      ),
    );
    return confirmed == true;
  }

  @override
  Widget build(BuildContext context) {
    String? payload;
    String? error;
    try {
      payload = PromptPayQrPayload.build(
        target: promptPayId,
        amount: totalAmount,
      );
    } on Object catch (caught) {
      error = caught.toString().replaceFirst('Invalid argument(s): ', '');
    }

    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text('QR PromptPay', style: AppTypography.headingH4),
      content: SizedBox(
        width: 360.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '฿${totalAmount.toStringAsFixed(2)}',
              style: AppTypography.displayTitle.copyWith(
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: AppSpacing.md.h),
            if (payload != null)
              QrImageView(
                data: payload,
                size: 220.w,
                backgroundColor: AppColors.surface,
              )
            else
              Text(
                error ?? 'สร้าง QR ไม่ได้',
                style: AppTypography.bodyM.copyWith(color: AppColors.error),
              ),
            SizedBox(height: AppSpacing.md.h),
            Text(
              'PromptPay: $promptPayId',
              style: AppTypography.captionM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('ยกเลิก'),
        ),
        TextButton(
          onPressed: payload == null
              ? null
              : () => Navigator.of(context).pop(true),
          child: const Text('ยืนยันรับเงิน'),
        ),
      ],
    );
  }
}
