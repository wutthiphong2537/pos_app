import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:products/products.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProductGridTile extends StatelessWidget {
  const ProductGridTile({
    super.key,
    required this.product,
    this.isLoading = false,
    this.cartQuantity = 0,
    this.onTap,
    this.onRemoveFromCart,
  });

  final ProductEntity product;
  final bool isLoading;
  final int cartQuantity;
  final VoidCallback? onTap;
  final VoidCallback? onRemoveFromCart;

  static final ProductEntity skeletonPlaceholder = ProductEntity(
    id: 'skeleton',
    name: 'สินค้าตัวอย่าง',
    unit: 'ชิ้น',
    price: 49,
    stock: 10,
    isActive: true,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = !isLoading && product.stock <= 0;
    final inCart = cartQuantity > 0;

    return Skeletonizer(
      enabled: isLoading,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.outline.withValues(alpha: 0.6)),
              borderRadius: BorderRadius.circular(AppRadius.sm.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      _ProductImage(product: product, isLoading: isLoading),
                      if (inCart) ...[
                        Positioned(
                          top: AppSpacing.xs.h,
                          left: AppSpacing.xs.w,
                          child: _Badge(
                            label: '$cartQuantity',
                            color: AppColors.primary,
                          ),
                        ),
                        Positioned(
                          top: 28.h,
                          left: AppSpacing.xs.w,
                          child: _IconBadge(
                            icon: Icons.delete_outline,
                            color: AppColors.error,
                            onTap: onRemoveFromCart,
                          ),
                        ),
                      ],
                      if (isOutOfStock)
                        Positioned(
                          top: AppSpacing.xs.h,
                          right: AppSpacing.xs.w,
                          child: _Badge(
                            label: 'หมด',
                            color: AppColors.error,
                            compact: true,
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.sm.w,
                    AppSpacing.xs.h,
                    AppSpacing.sm.w,
                    AppSpacing.sm.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: AppTypography.bodyM.copyWith(fontSize: 11.sp),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '฿${product.price.toStringAsFixed(2)}',
                        style: AppTypography.headingH4.copyWith(
                          color: AppColors.primary,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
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

class _ProductImage extends StatelessWidget {
  const _ProductImage({
    required this.product,
    required this.isLoading,
  });

  final ProductEntity product;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ProductThumbnail(
      imageLocalPath: isLoading ? null : product.imageLocalPath,
      imageUrl: isLoading ? null : product.imageUrl,
      placeholderLabel: isLoading ? '...' : product.name,
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.color,
    this.compact = false,
  });

  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: compact ? 28.w : 20.w),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm.w : AppSpacing.xs.w,
        vertical: 2.h,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
      ),
      child: Text(
        label,
        style: AppTypography.captionM.copyWith(
          color: AppColors.onPrimary,
          fontSize: 10.sp,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.sm.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        child: SizedBox(
          width: 22.w,
          height: 22.w,
          child: Icon(icon, size: 14.sp, color: AppColors.onPrimary),
        ),
      ),
    );
  }
}
