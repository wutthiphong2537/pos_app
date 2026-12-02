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
    final borderWidth = inCart ? 2.0 : 1.0;
    final radius = BorderRadius.circular(AppRadius.lg.r);

    return Skeletonizer(
      enabled: isLoading,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: radius,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: radius,
              boxShadow: AppShadows.card,
            ),
            // Draw border above children so image/price don't cover it.
            foregroundDecoration: BoxDecoration(
              border: Border.all(
                color: inCart ? AppColors.brand : AppColors.outline,
                width: borderWidth,
              ),
              borderRadius: radius,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _ProductVisual(product: product, isLoading: isLoading),
                      if (!isLoading)
                        Positioned(
                          left: AppSpacing.sm.w,
                          right: AppSpacing.sm.w,
                          bottom: AppSpacing.sm.h,
                          child: Text(
                            product.name,
                            style: AppTypography.bodyM.copyWith(
                              color: AppColors.onPrimary,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              shadows: const [
                                Shadow(color: Colors.black54, blurRadius: 4),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      if (!isLoading)
                        Positioned(
                          top: AppSpacing.xs.h,
                          left: AppSpacing.xs.w,
                          right: AppSpacing.xs.w,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (inCart)
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CommonStatusBadge(
                                      label: '$cartQuantity',
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(height: AppSpacing.xs.h),
                                    CommonStatusIconBadge(
                                      icon: Icons.delete_outline,
                                      color: AppColors.error,
                                      onTap: onRemoveFromCart,
                                    ),
                                  ],
                                ),
                              const Spacer(),
                              Wrap(
                                spacing: AppSpacing.xs.w,
                                runSpacing: AppSpacing.xs.h,
                                alignment: WrapAlignment.end,
                                children: [
                                  if (product.isQuickKey)
                                    const CommonStatusIconBadge(
                                      icon: Icons.bolt,
                                      color: AppColors.warningDark,
                                    ),
                                  if (product.hasExpiryWarning)
                                    CommonStatusIconBadge(
                                      icon:
                                          product.expiryStatus ==
                                              ProductExpiryStatus.expired
                                          ? Icons.event_busy
                                          : Icons.event_available,
                                      color:
                                          product.expiryStatus ==
                                              ProductExpiryStatus.expired
                                          ? AppColors.error
                                          : AppColors.warningDark,
                                    ),
                                  if (isOutOfStock)
                                    const CommonStatusBadge(
                                      label: 'หมด',
                                      color: AppColors.error,
                                      compact: true,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                ColoredBox(
                  color: AppColors.neutralLightLight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm.w,
                      vertical: AppSpacing.sm.h,
                    ),
                    child: Text(
                      '฿${product.price.toStringAsFixed(2)}',
                      style: AppTypography.headingH4.copyWith(
                        color: AppColors.primary,
                        fontSize: 13.sp,
                      ),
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

class _ProductVisual extends StatelessWidget {
  const _ProductVisual({required this.product, required this.isLoading});

  final ProductEntity product;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ProductThumbnail(
      imageLocalPath: isLoading ? null : product.imageLocalPath,
      imageUrl: isLoading ? null : product.imageUrl,
      placeholderLabel: '',
      backgroundColor: AppColors.neutralDarkDark,
      borderRadius: BorderRadius.zero,
    );
  }
}
