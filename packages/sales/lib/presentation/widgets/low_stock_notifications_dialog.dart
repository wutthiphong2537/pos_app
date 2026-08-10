import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:products/products.dart';

class LowStockNotificationsDialog extends StatelessWidget {
  const LowStockNotificationsDialog({
    super.key,
    required this.products,
  });

  final List<ProductEntity> products;

  static Future<void> show({
    required BuildContext context,
    required List<ProductEntity> products,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => LowStockNotificationsDialog(products: products),
    );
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
        constraints: BoxConstraints(maxWidth: 400.w, maxHeight: 520.h),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 22.sp,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Text(
                    'แจ้งเตือนสต็อกใกล้หมด',
                    style: AppTypography.headingH3,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      size: 20.sp,
                      color: AppColors.onSurfaceVariant,
                    ),
                    tooltip: 'ปิด',
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm.h),
              Flexible(
                child: products.isEmpty
                    ? _EmptyState()
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: products.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: AppSpacing.sm.h),
                        itemBuilder: (context, index) =>
                            _LowStockTile(product: products[index]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 40.sp,
            color: AppColors.onSurfaceVariant,
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            'สต็อกสินค้าอยู่ในระดับปกติ',
            style: AppTypography.bodyM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LowStockTile extends StatelessWidget {
  const _LowStockTile({required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = product.stock <= 0;
    final accent = isOutOfStock ? AppColors.error : AppColors.primary;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md.w,
        vertical: AppSpacing.sm.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          Icon(
            isOutOfStock
                ? Icons.remove_shopping_cart_outlined
                : Icons.inventory_2_outlined,
            size: 20.sp,
            color: accent,
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: AppTypography.bodyM,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (product.sku?.isNotEmpty ?? false)
                  Text(
                    product.sku!,
                    style: AppTypography.captionM.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Text(
            isOutOfStock ? 'หมด' : 'เหลือ ${product.stock} ${product.unit}',
            style: AppTypography.captionM.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
