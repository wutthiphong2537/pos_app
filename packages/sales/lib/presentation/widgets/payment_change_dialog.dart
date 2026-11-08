import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/cart_item_entity.dart';

class PaymentChangeDialog extends StatefulWidget {
  const PaymentChangeDialog({
    super.key,
    required this.sale,
    this.autoCloseDuration = const Duration(seconds: 5),
    this.onPrintReceipt,
  });

  final CompletedSaleEntity sale;
  final Duration autoCloseDuration;
  final VoidCallback? onPrintReceipt;

  static Future<void> show({
    required BuildContext context,
    required CompletedSaleEntity sale,
    VoidCallback? onPrintReceipt,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentChangeDialog(
        sale: sale,
        onPrintReceipt: onPrintReceipt,
      ),
    );
  }

  @override
  State<PaymentChangeDialog> createState() => _PaymentChangeDialogState();
}

class _PaymentChangeDialogState extends State<PaymentChangeDialog> {
  Timer? _autoCloseTimer;
  late int _secondsRemaining;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.autoCloseDuration.inSeconds;
    _startAutoCloseTimer();
  }

  void _startAutoCloseTimer() {
    _autoCloseTimer?.cancel();
    _autoCloseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final next = _secondsRemaining - 1;
      if (next <= 0) {
        timer.cancel();
        _close();
        return;
      }

      setState(() => _secondsRemaining = next);
    });
  }

  void _close() {
    _autoCloseTimer?.cancel();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _onPrintReceipt() {
    widget.onPrintReceipt?.call();
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.xl.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 400.w),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg.w,
                AppSpacing.xl.w,
                AppSpacing.lg.w,
                AppSpacing.lg.w,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.sale.paymentMethod.recordsChange
                        ? 'เงินทอน'
                        : 'ชำระสำเร็จ',
                    style: AppTypography.headingH3,
                  ),
                  SizedBox(height: AppSpacing.lg.h),
                  Text(
                    widget.sale.paymentMethod.recordsChange
                        ? '฿${widget.sale.changeAmount.toStringAsFixed(2)}'
                        : widget.sale.paymentMethod.label,
                    style: AppTypography.displayTitle.copyWith(
                      color: AppColors.primary,
                      fontSize: 48.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  _SummaryRow(
                    label: 'ยอดชำระ',
                    value: widget.sale.totalAmount,
                  ),
                  SizedBox(height: AppSpacing.xs.h),
                  _SummaryRow(
                    label: 'ช่องทาง',
                    textValue: widget.sale.paymentMethod.label,
                  ),
                  SizedBox(height: AppSpacing.xs.h),
                  _SummaryRow(
                    label: 'รับเงิน',
                    value: widget.sale.cashReceived,
                  ),
                  SizedBox(height: AppSpacing.lg.h),
                  CommonButton(
                    label: 'พิมพ์ใบเสร็จ',
                    leading: Icon(
                      Icons.print_outlined,
                      size: 18.sp,
                      color: AppColors.onPrimary,
                    ),
                    onPressed: _onPrintReceipt,
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  Text(
                    'ปิดอัตโนมัติใน $_secondsRemaining วินาที',
                    style: AppTypography.captionM.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: AppSpacing.sm.h,
              right: AppSpacing.sm.w,
              child: IconButton(
                onPressed: _close,
                icon: Icon(
                  Icons.close,
                  size: 22.sp,
                  color: AppColors.onSurfaceVariant,
                ),
                tooltip: 'ปิด',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    this.value,
    this.textValue,
  });

  final String label;
  final double? value;
  final String? textValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodyM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        Text(
          textValue ?? '฿${value!.toStringAsFixed(2)}',
          style: AppTypography.bodyM,
        ),
      ],
    );
  }
}
