import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../domain/entities/category_entity.dart';

class CategoryListItem extends StatelessWidget {
  const CategoryListItem({
    super.key,
    required this.category,
    this.isLoading = false,
    this.onTap,
    this.onDelete,
    this.onMoveUp,
    this.onMoveDown,
    this.canMoveUp = false,
    this.canMoveDown = false,
  });

  final CategoryEntity category;
  final bool isLoading;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final bool canMoveUp;
  final bool canMoveDown;

  static final CategoryEntity skeletonPlaceholder = CategoryEntity(
    id: 'skeleton',
    name: 'หมวดหมู่ตัวอย่าง',
    productCount: 5,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: isLoading,
      child: CommonCard(
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: AppTypography.headingH4,
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      'สินค้า ${category.productCount} รายการ',
                      style: AppTypography.bodyM.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLoading && onMoveUp != null && onMoveDown != null) ...[
                IconButton(
                  onPressed: canMoveUp ? onMoveUp : null,
                  icon: const Icon(Icons.arrow_upward),
                  tooltip: 'เลื่อนขึ้น',
                ),
                IconButton(
                  onPressed: canMoveDown ? onMoveDown : null,
                  icon: const Icon(Icons.arrow_downward),
                  tooltip: 'เลื่อนลง',
                ),
              ],
              if (!isLoading && onDelete != null)
                IconButton(
                  onPressed: category.productCount > 0 ? null : onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: category.productCount > 0
                        ? AppColors.onSurfaceVariant
                        : AppColors.error,
                  ),
                  tooltip: category.productCount > 0
                      ? 'มีสินค้าในหมวดนี้ — ลบไม่ได้'
                      : 'ลบหมวดหมู่',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
