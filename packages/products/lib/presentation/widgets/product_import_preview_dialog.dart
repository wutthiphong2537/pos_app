import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/product_import_preview.dart';

class ProductImportPreviewDialog extends StatelessWidget {
  const ProductImportPreviewDialog({
    super.key,
    required this.preview,
  });

  final ProductImportPreview preview;

  static Future<bool?> show({
    required BuildContext context,
    required ProductImportPreview preview,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => ProductImportPreviewDialog(preview: preview),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorRows = preview.rows.where((row) => row.hasError).toList();

    return AlertDialog(
      title: const Text('ตรวจสอบก่อนนำเข้า'),
      content: SizedBox(
        width: 480.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'พร้อมนำเข้า ${preview.validCount} แถว'
              '${preview.errorCount > 0 ? ' · ข้อผิดพลาด ${preview.errorCount} แถว' : ''}',
              style: AppTypography.bodyM,
            ),
            if (errorRows.isNotEmpty) ...[
              SizedBox(height: AppSpacing.md.h),
              Text(
                'รายการข้อผิดพลาด',
                style: AppTypography.headingH4,
              ),
              SizedBox(height: AppSpacing.sm.h),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 240.h),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: errorRows.length,
                  separatorBuilder: (_, _) => SizedBox(height: AppSpacing.xs.h),
                  itemBuilder: (context, index) {
                    final row = errorRows[index];
                    return Text(
                      'แถว ${row.row.rowNumber}: ${row.error}',
                      style: AppTypography.captionM.copyWith(
                        color: AppColors.error,
                        fontSize: 11.sp,
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(
          onPressed: preview.canImport
              ? () => Navigator.of(context).pop(true)
              : null,
          child: const Text('นำเข้า'),
        ),
      ],
    );
  }
}
