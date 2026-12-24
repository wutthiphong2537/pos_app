import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:products/products.dart';

import '../../domain/repositories/sales_display_preferences.dart';

/// Reorder (and optionally remove) sales quick-key products already marked
/// via the product form (`isQuickKey`).
class ManageQuickKeysDialog extends StatefulWidget {
  const ManageQuickKeysDialog({
    required this.allProducts,
    required this.initialOrder,
    super.key,
  });

  final List<ProductEntity> allProducts;
  final List<String> initialOrder;

  static Future<List<String>?> show({
    required BuildContext context,
    required List<ProductEntity> products,
    required List<String> quickKeyOrder,
  }) {
    return showDialog<List<String>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ManageQuickKeysDialog(
        allProducts: products,
        initialOrder: quickKeyOrder,
      ),
    );
  }

  @override
  State<ManageQuickKeysDialog> createState() => _ManageQuickKeysDialogState();
}

class _ManageQuickKeysDialogState extends State<ManageQuickKeysDialog> {
  late List<ProductEntity> _ordered;
  var _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final byId = {
      for (final product in widget.allProducts)
        if (product.isQuickKey) product.id: product,
    };
    final ordered = <ProductEntity>[];
    for (final id in widget.initialOrder) {
      final product = byId.remove(id);
      if (product != null) {
        ordered.add(product);
      }
    }
    ordered.addAll(byId.values);
    _ordered = ordered;
  }

  void _onReorderItem(int oldIndex, int newIndex) {
    setState(() {
      final item = _ordered.removeAt(oldIndex);
      _ordered.insert(newIndex, item);
    });
  }

  void _removeAt(int index) {
    setState(() => _ordered.removeAt(index));
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });

    final saveProduct = GetIt.I<SaveProductUseCase>();
    final prefs = GetIt.I<SalesDisplayPreferences>();
    final selectedIds = _ordered.map((p) => p.id).toList(growable: false);
    final selectedSet = selectedIds.toSet();
    final previousQuick = widget.allProducts.where((p) => p.isQuickKey);

    try {
      for (final product in previousQuick) {
        if (!selectedSet.contains(product.id)) {
          final result = await saveProduct.execute(
            SaveProductParams(
              product: product.copyWith(
                isQuickKey: false,
                updatedAt: DateTime.now(),
              ),
            ),
          );
          if (result.isFailure) {
            throw result.errorOrThrow;
          }
        }
      }

      await prefs.setQuickKeyOrder(selectedIds);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(selectedIds);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = error is ApiException ? error.message : error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('จัดเรียงสินค้าลัดหน้าขาย'),
      content: SizedBox(
        width: 480.w,
        height: 420.h,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'ลากเพื่อเรียงลำดับ — สินค้าด้านบนจะแสดงก่อนในกริด\n'
              'เพิ่ม/ปิดสินค้าลัดได้ที่ฟอร์มสินค้า',
              style: AppTypography.bodyM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: AppSpacing.md.h),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.outline),
                  borderRadius: BorderRadius.circular(AppRadius.md.r),
                ),
                child: _ordered.isEmpty
                    ? Center(
                        child: Text(
                          'ยังไม่มีสินค้าลัด',
                          style: AppTypography.bodyM.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ReorderableListView.builder(
                        buildDefaultDragHandles: false,
                        itemCount: _ordered.length,
                        onReorderItem: _isSaving
                            ? (oldIndex, newIndex) {}
                            : _onReorderItem,
                        itemBuilder: (context, index) {
                          final product = _ordered[index];
                          return ListTile(
                            key: ValueKey(product.id),
                            leading: ReorderableDragStartListener(
                              index: index,
                              child: const Icon(Icons.drag_handle),
                            ),
                            title: Text(
                              product.name,
                              style: AppTypography.bodyM,
                            ),
                            subtitle: Text(
                              '฿${product.price.toStringAsFixed(0)}',
                              style: AppTypography.captionM.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: 'ลบออกจากสินค้าลัด',
                              onPressed: _isSaving
                                  ? null
                                  : () => _removeAt(index),
                              icon: const Icon(Icons.close),
                            ),
                          );
                        },
                      ),
              ),
            ),
            if (_error != null) ...[
              SizedBox(height: AppSpacing.sm.h),
              Text(
                _error!,
                style: AppTypography.bodyM.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('ยกเลิก'),
        ),
        CommonButton(
          label: 'บันทึก',
          expand: false,
          isLoading: _isSaving,
          onPressed: _isSaving ? null : () => unawaited(_save()),
        ),
      ],
    );
  }
}
