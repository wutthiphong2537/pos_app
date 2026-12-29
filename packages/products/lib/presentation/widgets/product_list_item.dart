import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/entities/product_entity.dart';
import 'product_status_icon.dart';
import 'product_table_columns.dart';
import 'product_thumbnail.dart';

class ProductListItem extends StatelessWidget {
  const ProductListItem({
    super.key,
    required this.product,
    this.isLoading = false,
    this.onTap,
    this.onEdit,
  });

  final ProductEntity product;
  final bool isLoading;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  static final ProductEntity skeletonPlaceholder = ProductEntity(
    id: 'skeleton',
    name: 'สินค้าตัวอย่างชื่อยาว',
    unit: 'ชิ้น',
    price: 99.5,
    stock: 12,
    isActive: true,
    isQuickKey: true,
    isVatable: true,
    tracksExpiry: false,
    barcode: '8850000000000',
    sku: 'SKU-001',
    categoryName: 'เครื่องดื่ม',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  static const double rowHeight = 56;

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: isLoading,
      child: Material(
        color: AppColors.surface,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          child: Container(
            height: rowHeight,
            padding: const EdgeInsets.symmetric(
              horizontal: ProductTableColumns.horizontalPadding,
            ),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.outline)),
            ),
            child: Row(
              children: [
                ProductTableColumns.cell(
                  width: ProductTableColumns.sku,
                  child: Text(
                    product.sku?.isNotEmpty == true ? product.sku! : '-',
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      SizedBox(
                        width: 36,
                        height: 36,
                        child: ProductThumbnail(
                          imageLocalPath: product.imageLocalPath,
                          imageUrl: product.imageUrl,
                          placeholderLabel: product.name,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: AppTypography.bodyM.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (product.barcode?.isNotEmpty == true)
                              Text(
                                product.barcode!,
                                style: AppTypography.captionM.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w400,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ProductTableColumns.cell(
                  width: ProductTableColumns.category,
                  child: Text(
                    product.categoryName?.isNotEmpty == true
                        ? product.categoryName!
                        : '-',
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ProductTableColumns.cell(
                  width: ProductTableColumns.price,
                  alignment: Alignment.centerRight,
                  child: Text(
                    '฿ ${product.price.toStringAsFixed(2)}',
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ProductTableColumns.cell(
                  width: ProductTableColumns.unit,
                  alignment: Alignment.center,
                  child: Text(
                    product.unit,
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ProductTableColumns.cell(
                  width: ProductTableColumns.stock,
                  alignment: Alignment.center,
                  child: Text(
                    '${product.stock}',
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ProductTableColumns.cell(
                  width: ProductTableColumns.status,
                  child: ProductStatusIconRow(
                    isActive: product.isActive,
                    isQuickKey: product.isQuickKey,
                    isVatable: product.isVatable,
                    earnsPoints: product.earnsPoints,
                    tracksExpiry: product.tracksExpiry,
                  ),
                ),
                ProductTableColumns.cell(
                  width: ProductTableColumns.actions,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ActionIconButton(
                        tooltip: 'ดู ${product.name}',
                        icon: Icons.visibility_outlined,
                        onPressed: isLoading ? null : onTap,
                      ),
                      const SizedBox(width: 6),
                      _ActionIconButton(
                        tooltip: 'แก้ไข ${product.name}',
                        icon: Icons.edit_outlined,
                        onPressed: isLoading ? null : (onEdit ?? onTap),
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

class ProductListHeader extends StatelessWidget {
  const ProductListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final headerStyle = AppTypography.bodyS.copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.onSurface,
    );

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(
        horizontal: ProductTableColumns.horizontalPadding,
      ),
      color: const Color(0xFFF2F2F2),
      child: Row(
        children: [
          ProductTableColumns.cell(
            width: ProductTableColumns.sku,
            child: Text('SKU', style: headerStyle),
          ),
          Expanded(child: Text('ชื่อสินค้า', style: headerStyle)),
          ProductTableColumns.cell(
            width: ProductTableColumns.category,
            child: Text('หมวดหมู่', style: headerStyle),
          ),
          ProductTableColumns.cell(
            width: ProductTableColumns.price,
            alignment: Alignment.centerRight,
            child: Text('ราคา', style: headerStyle),
          ),
          ProductTableColumns.cell(
            width: ProductTableColumns.unit,
            alignment: Alignment.center,
            child: Text('หน่วย', style: headerStyle),
          ),
          ProductTableColumns.cell(
            width: ProductTableColumns.stock,
            alignment: Alignment.center,
            child: Text('สต็อก', style: headerStyle),
          ),
          ProductTableColumns.cell(
            width: ProductTableColumns.status,
            child: Text('สถานะ', style: headerStyle),
          ),
          ProductTableColumns.cell(
            width: ProductTableColumns.actions,
            alignment: Alignment.center,
            child: Text('จัดการ', style: headerStyle),
          ),
        ],
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.tooltip,
    required this.icon,
    this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(5),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(5),
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: AppColors.outline),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 14, color: AppColors.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
