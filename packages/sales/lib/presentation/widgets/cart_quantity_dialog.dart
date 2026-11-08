import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/cart_item_entity.dart';

class CartQuantityDialog extends StatefulWidget {
  const CartQuantityDialog({super.key, required this.item});

  final CartItemEntity item;

  static Future<int?> show({
    required BuildContext context,
    required CartItemEntity item,
  }) {
    return showDialog<int>(
      context: context,
      builder: (context) => CartQuantityDialog(item: item),
    );
  }

  @override
  State<CartQuantityDialog> createState() => _CartQuantityDialogState();
}

class _CartQuantityDialogState extends State<CartQuantityDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.item.quantity}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 0) {
      setState(() => _errorMessage = 'กรุณาระบุจำนวนที่ถูกต้อง');
      return;
    }

    Navigator.of(context).pop(parsed);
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
        constraints: BoxConstraints(maxWidth: 360.w),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'แก้ไขจำนวน',
                style: AppTypography.headingH3,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.sm.h),
              Text(
                widget.item.productName,
                style: AppTypography.bodyM,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                widget.item.availableStock <= 0
                    ? 'คงเหลือ ${widget.item.availableStock} ${widget.item.unit} (ขายเกินได้)'
                    : 'คงเหลือ ${widget.item.availableStock} ${widget.item.unit}',
                style: AppTypography.captionM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.lg.h),
              CommonTextField(
                controller: _controller,
                label: 'จำนวน',
                hintText: '0',
                onChanged: (_) => setState(() => _errorMessage = null),
              ),
              if (_errorMessage != null) ...[
                SizedBox(height: AppSpacing.sm.h),
                Text(
                  _errorMessage!,
                  style: AppTypography.captionM.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
              SizedBox(height: AppSpacing.lg.h),
              Row(
                children: [
                  Expanded(
                    child: CommonButton(
                      label: 'ยกเลิก',
                      variant: CommonButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: CommonButton(
                      label: 'ยืนยัน',
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
