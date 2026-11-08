import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:products/products.dart';

class SalesQuickKeysRow extends StatelessWidget {
  const SalesQuickKeysRow({
    super.key,
    required this.products,
    required this.onProductTap,
  });

  final List<ProductEntity> products;
  final ValueChanged<ProductEntity> onProductTap;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 72.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
        itemCount: products.length,
        separatorBuilder: (_, _) => SizedBox(width: AppSpacing.sm.w),
        itemBuilder: (context, index) {
          final product = products[index];
          final isOutOfStock = product.stock <= 0;

          return _QuickKeyButton(
            product: product,
            isOutOfStock: isOutOfStock,
            onTap: () => onProductTap(product),
          );
        },
      ),
    );
  }
}

class _QuickKeyButton extends StatelessWidget {
  const _QuickKeyButton({
    required this.product,
    required this.isOutOfStock,
    this.onTap,
  });

  final ProductEntity product;
  final bool isOutOfStock;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.sm.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.outline.withValues(alpha: 0.6)),
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
          ),
          child: SizedBox(
            width: 120.w,
            child: Row(
              children: [
                SizedBox(
                  width: 48.w,
                  height: double.infinity,
                  child: ProductThumbnail(
                    imageLocalPath: product.imageLocalPath,
                    imageUrl: product.imageUrl,
                    placeholderLabel: product.name,
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm.w,
                      vertical: AppSpacing.xs.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          product.name,
                          style: AppTypography.captionM.copyWith(fontSize: 10.sp),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          product.stock <= 0
                              ? '฿${product.price.toStringAsFixed(0)} · หมด'
                              : '฿${product.price.toStringAsFixed(0)}',
                          style: AppTypography.captionM.copyWith(
                            color: product.stock <= 0
                                ? AppColors.warningDark
                                : AppColors.primary,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
