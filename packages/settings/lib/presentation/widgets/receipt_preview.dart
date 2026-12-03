import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:sales/sales.dart';

class ReceiptPreview extends StatelessWidget {
  const ReceiptPreview({
    super.key,
    required this.store,
    required this.layout,
    required this.paperWidthMm,
  });

  final StoreSettings store;
  final ReceiptLayout layout;
  final int paperWidthMm;

  @override
  Widget build(BuildContext context) {
    final text = ReceiptFormatter.format(
      CompletedSaleEntity.sample(),
      store: store,
      layout: layout,
      paperWidthMm: paperWidthMm,
    );
    final width = paperWidthMm >= 80 ? 280.0 : 220.0;

    return Container(
      width: width,
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: AppTypography.bodyS.copyWith(
          fontFamily: 'monospace',
          height: 1.35,
          color: Colors.black87,
        ),
      ),
    );
  }
}
