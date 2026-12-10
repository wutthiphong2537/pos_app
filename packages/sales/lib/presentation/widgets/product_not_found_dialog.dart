import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class ProductNotFoundDialog extends StatelessWidget {
  const ProductNotFoundDialog({super.key, required this.query});

  final String query;

  static Future<void> show({
    required BuildContext context,
    required String query,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => ProductNotFoundDialog(query: query),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text('ไม่พบสินค้า', style: AppTypography.headingH4),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ไม่พบสินค้าจากบาร์โค้ดหรือรหัสที่สแกน',
            style: AppTypography.bodyM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            query,
            style: AppTypography.bodyM.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ตกลง'),
        ),
      ],
    );
  }
}
