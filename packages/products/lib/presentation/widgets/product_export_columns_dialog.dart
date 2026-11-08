import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/product_export_column.dart';

Future<List<ProductExportColumn>?> showProductExportColumnsDialog(
  BuildContext context,
) {
  final selected = {...ProductExportColumn.defaults};

  return showDialog<List<ProductExportColumn>>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text('เลือกคอลัมน์ส่งออก', style: AppTypography.headingH4),
          content: SizedBox(
            width: 420.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        if (selected.length == ProductExportColumn.values.length) {
                          selected.clear();
                        } else {
                          selected
                            ..clear()
                            ..addAll(ProductExportColumn.values);
                        }
                      });
                    },
                    child: Text(
                      selected.length == ProductExportColumn.values.length
                          ? 'ยกเลิกทั้งหมด'
                          : 'เลือกทั้งหมด',
                    ),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final column in ProductExportColumn.values)
                        CheckboxListTile(
                          value: selected.contains(column),
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                selected.add(column);
                              } else {
                                selected.remove(column);
                              }
                            });
                          },
                          title: Text(column.label),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('ยกเลิก'),
            ),
            TextButton(
              onPressed: selected.isEmpty
                  ? null
                  : () {
                      final ordered = ProductExportColumn.values
                          .where(selected.contains)
                          .toList(growable: false);
                      Navigator.of(dialogContext).pop(ordered);
                    },
              child: const Text('ส่งออก'),
            ),
          ],
        );
      },
    ),
  );
}
