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
    final palette = Pastel.forKey(product.id);
    final selected = Pastel.of('orange');
    final radius = BorderRadius.circular(AppRadius.lg.r);
    final nameStyle = AppTypography.bodyS.copyWith(
      color: PastelColors.ink,
      fontSize: 11.sp,
      height: 1.3,
      fontWeight: FontWeight.w500,
    );

    return Skeletonizer(
      enabled: isLoading,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: Pastel.shadow(
            inCart ? selected : palette,
            alpha: inCart ? 0.22 : 0.1,
            blur: 10,
            dy: 4,
          ),
        ),
        child: Material(
          color: inCart ? selected.slotBg : PastelColors.surface,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isLoading ? null : onTap,
            borderRadius: radius,
            child: Container(
              padding: EdgeInsets.all(5.r),
              foregroundDecoration: BoxDecoration(
                border: Border.all(
                  color: inCart ? selected.accent : PastelColors.border,
                  width: inCart ? 2 : 1,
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
                        ProductThumbnail(
                          imageLocalPath: isLoading
                              ? null
                              : product.imageLocalPath,
                          imageUrl: isLoading ? null : product.imageUrl,
                          borderRadius: BorderRadius.circular(AppRadius.md.r),
                          placeholder: _PastelPlaceholder(
                            palette: palette,
                            label: isLoading ? '' : product.name,
                          ),
                        ),
                        if (!isLoading)
                          Positioned(
                            top: 4.h,
                            left: 4.w,
                            right: 4.w,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (inCart)
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      PastelChip(
                                        label: '$cartQuantity',
                                        background: selected.accentDark,
                                        foreground: Colors.white,
                                        border: Colors.white,
                                        fontSize: 11,
                                      ),
                                      SizedBox(height: 4.h),
                                      PastelIconButton(
                                        icon: Icons.delete_outline_rounded,
                                        danger: true,
                                        size: 24,
                                        onPressed: onRemoveFromCart,
                                      ),
                                    ],
                                  ),
                                Expanded(
                                  child: Wrap(
                                    spacing: 3.w,
                                    runSpacing: 3.h,
                                    alignment: WrapAlignment.end,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (product.isQuickKey)
                                        _StatusDot(
                                          icon: Icons.bolt_rounded,
                                          background: selected.bgFrom,
                                          foreground: selected.accentDark,
                                        ),
                                      if (product.hasExpiryWarning)
                                        product.expiryStatus ==
                                                ProductExpiryStatus.expired
                                            ? const _StatusDot(
                                                icon: Icons.event_busy_rounded,
                                                background:
                                                    PastelColors.dangerBg,
                                                foreground:
                                                    PastelColors.dangerInk,
                                              )
                                            : _StatusDot(
                                                icon: Icons
                                                    .event_available_rounded,
                                                background: selected.bgFrom,
                                                foreground: selected.accentDark,
                                              ),
                                      if (isOutOfStock)
                                        const PastelChip(
                                          label: 'หมด',
                                          background: PastelColors.dangerBg,
                                          foreground: PastelColors.dangerInk,
                                          border: PastelColors.dangerBorder,
                                          fontSize: 9.5,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(3.w, 5.h, 3.w, 2.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 11.sp * 1.3 * 2 + 1,
                          child: Text(
                            product.name,
                            style: nameStyle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          '฿${product.price.toStringAsFixed(2)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.headingH4.copyWith(
                            color: selected.accentDark,
                            fontSize: 13.sp,
                            height: 1.3,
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
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    width: 18.w,
    height: 18.w,
    decoration: BoxDecoration(
      color: background,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white),
    ),
    child: Icon(icon, size: 12.sp, color: foreground),
  );
}

class _PastelPlaceholder extends StatelessWidget {
  const _PastelPlaceholder({required this.palette, required this.label});

  final StampCardPalette palette;
  final String label;

  @override
  Widget build(BuildContext context) {
    // Skip leading digits and Thai leading vowels so the initial is a
    // consonant.
    final trimmed = label.replaceFirst(RegExp(r'^[\s\d.,\-เแโใไ]+'), '');
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: Pastel.surface(palette)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: -16.r,
              bottom: -18.r,
              child: Container(
                width: 56.r,
                height: 56.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ),
            if (trimmed.isNotEmpty)
              Center(
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.75),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    trimmed.characters.first.toUpperCase(),
                    style: AppTypography.headingH4.copyWith(
                      fontSize: 17.sp,
                      height: 1.2,
                      color: palette.accentDark,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
