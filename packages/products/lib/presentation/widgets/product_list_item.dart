import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/entities/product_entity.dart';
import 'product_thumbnail.dart';

class ProductListItem extends StatelessWidget {
  const ProductListItem({
    super.key,
    required this.product,
    this.isLoading = false,
    this.onTap,
  });

  final ProductEntity product;
  final bool isLoading;
  final VoidCallback? onTap;

  static final ProductEntity skeletonPlaceholder = ProductEntity(
    id: 'skeleton',
    name: 'สินค้าตัวอย่างชื่อยาว',
    unit: 'ชิ้น',
    price: 99.5,
    stock: 12,
    isActive: true,
    barcode: '8850000000000',
    sku: 'SKU-001',
    categoryName: 'เครื่องดื่ม',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: isLoading,
      child: Opacity(
        opacity: product.isActive ? 1 : 0.55,
        child: CommonCard(
          child: InkWell(
            onTap: isLoading ? null : onTap,
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            child: Row(
              children: [
                SizedBox(
                  width: 56.w,
                  height: 56.w,
                  child: ProductThumbnail(
                    imageLocalPath: product.imageLocalPath,
                    imageUrl: product.imageUrl,
                    placeholderLabel: product.name,
                  ),
                ),
                SizedBox(width: AppSpacing.md.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              product.name,
                              style: AppTypography.headingH4,
                            ),
                          ),
                          if (!product.isActive) ...[
                            SizedBox(width: AppSpacing.sm.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm.w,
                                vertical: AppSpacing.xs.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.errorLight,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm.r),
                              ),
                              child: Text(
                                'ปิดใช้งาน',
                                style: AppTypography.captionM.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      _subtitle,
                      style: AppTypography.bodyM.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '฿${product.price.toStringAsFixed(2)}',
                    style: AppTypography.headingH4.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs.h),
                  Text(
                    'คงเหลือ ${product.stock} ${product.unit}',
                    style: AppTypography.captionM.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  String get _subtitle {
    final parts = <String>[
      if (product.barcode != null) 'BC: ${product.barcode}',
      if (product.sku != null) 'SKU: ${product.sku}',
      if (product.categoryName != null) product.categoryName!,
    ];
    return parts.isEmpty ? '-' : parts.join(' · ');
  }
}
