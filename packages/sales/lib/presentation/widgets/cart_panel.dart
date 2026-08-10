import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:products/products.dart';

import '../../domain/entities/cart_item_entity.dart';

class CartPanel extends StatefulWidget {
  const CartPanel({
    super.key,
    required this.items,
    required this.totalAmount,
    required this.onRemove,
    required this.onIncrease,
    required this.onDecrease,
    required this.onEdit,
    required this.onCheckout,
    this.isCheckoutLoading = false,
  });

  final List<CartItemEntity> items;
  final double totalAmount;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onIncrease;
  final ValueChanged<String> onDecrease;
  final ValueChanged<CartItemEntity> onEdit;
  final VoidCallback onCheckout;
  final bool isCheckoutLoading;

  @override
  State<CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends State<CartPanel> {
  bool _isExpanded = true;

  int get _totalPieces =>
      widget.items.fold<int>(0, (sum, item) => sum + item.quantity);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.neutralDarkDarkest.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TotalsHeader(
            totalAmount: widget.totalAmount,
            isExpanded: _isExpanded,
            onToggle: () => setState(() => _isExpanded = !_isExpanded),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md.w,
              0,
              AppSpacing.md.w,
              AppSpacing.sm.h,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Shortcuts(
                    shortcuts: {
                      LogicalKeySet(LogicalKeyboardKey.f12): const ActivateIntent(),
                    },
                    child: Actions(
                      actions: {
                        ActivateIntent: CallbackAction<ActivateIntent>(
                          onInvoke: (_) {
                            if (!widget.isCheckoutLoading &&
                                widget.items.isNotEmpty) {
                              widget.onCheckout();
                            }
                            return null;
                          },
                        ),
                      },
                      child: SizedBox(
                      height: 52.h,
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: widget.items.isEmpty || widget.isCheckoutLoading
                            ? null
                            : widget.onCheckout,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.highlightLight,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md.r),
                          ),
                        ),
                        child: widget.isCheckoutLoading
                            ? SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.onPrimary,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'ชำระเงิน',
                                    style: AppTypography.actionM.copyWith(
                                      color: AppColors.onPrimary,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                  Text(
                                    '(F12)',
                                    style: AppTypography.captionM.copyWith(
                                      color: AppColors.onPrimary,
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
                ),
                SizedBox(width: AppSpacing.sm.w),
                _ToolbarIconButton(
                  icon: Icons.more_vert,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
            child: Text(
              '${widget.items.length} รายการ | $_totalPieces ชิ้น',
              style: AppTypography.captionM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          if (_isExpanded)
            Expanded(
              child: widget.items.isEmpty
                  ? Center(
                      child: Text(
                        'ยังไม่มีรายการ',
                        style: AppTypography.bodyM.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
                      itemCount: widget.items.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: AppColors.outline.withValues(alpha: 0.5),
                      ),
                      itemBuilder: (context, index) {
                        final item = widget.items[index];
                        return _CartLineItem(
                          index: index + 1,
                          item: item,
                          onRemove: () => widget.onRemove(item.productId),
                          onIncrease: () => widget.onIncrease(item.productId),
                          onDecrease: () => widget.onDecrease(item.productId),
                          onEdit: () => widget.onEdit(item),
                        );
                      },
                    ),
            ),
        ],
      ),
    );
  }
}

class _TotalsHeader extends StatelessWidget {
  const _TotalsHeader({
    required this.totalAmount,
    required this.isExpanded,
    required this.onToggle,
  });

  final double totalAmount;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.md.w),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'รวม',
                          style: AppTypography.captionM.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '${totalAmount.toStringAsFixed(2)} ฿',
                          style: AppTypography.bodyM,
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      'รวมสุทธิ',
                      style: AppTypography.captionM.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${totalAmount.toStringAsFixed(2)} ฿',
                      style: AppTypography.displayTitle.copyWith(
                        color: AppColors.primary,
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
              child: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartLineItem extends StatelessWidget {
  const _CartLineItem({
    required this.index,
    required this.item,
    required this.onRemove,
    required this.onIncrease,
    required this.onDecrease,
    required this.onEdit,
  });

  final int index;
  final CartItemEntity item;
  final VoidCallback onRemove;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final canIncrease = item.quantity < item.availableStock;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm.r),
                child: SizedBox(
                  width: 40.w,
                  height: 40.w,
                  child: ProductThumbnail(
                    imageLocalPath: item.imageLocalPath,
                    placeholderLabel: item.productName,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: Text(
                  '$index. ${item.productName}',
                  style: AppTypography.bodyM.copyWith(fontSize: 13.sp),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: AppSpacing.xs.w),
              Text(
                item.unitPrice.toStringAsFixed(2),
                style: AppTypography.headingH4.copyWith(fontSize: 14.sp),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs.h),
          Row(
            children: [
              _SmallActionButton(
                icon: Icons.delete_outline,
                color: AppColors.error,
                onPressed: onRemove,
              ),
              SizedBox(width: AppSpacing.xs.w),
              _SmallActionButton(
                icon: Icons.edit_outlined,
                onPressed: onEdit,
              ),
              const Spacer(),
              _QuantityStepper(
                quantity: item.quantity,
                canIncrease: canIncrease,
                onDecrease: onDecrease,
                onIncrease: canIncrease ? onIncrease : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.canIncrease,
    required this.onDecrease,
    this.onIncrease,
  });

  final int quantity;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _QtyButton(icon: Icons.remove, onPressed: onDecrease),
        Container(
          constraints: BoxConstraints(minWidth: 28.w),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs.w),
          child: Text(
            '$quantity',
            style: AppTypography.headingH4.copyWith(fontSize: 13.sp),
            textAlign: TextAlign.center,
          ),
        ),
        _QtyButton(
          icon: Icons.add,
          onPressed: canIncrease ? onIncrease : null,
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26.w,
      height: 26.w,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(color: AppColors.outline.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
          ),
        ),
        child: Icon(icon, size: 14.sp),
      ),
    );
  }
}

class _SmallActionButton extends StatelessWidget {
  const _SmallActionButton({
    required this.icon,
    this.color,
    this.onPressed,
  });

  final IconData icon;
  final Color? color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28.w,
      height: 28.w,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(color: AppColors.outline.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
          ),
        ),
        child: Icon(
          icon,
          size: 14.sp,
          color: color ?? AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ToolbarIconButton extends StatelessWidget {
  const _ToolbarIconButton({
    required this.icon,
    this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40.w,
      height: 40.w,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(color: AppColors.outline.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
          ),
        ),
        child: Icon(icon, size: 18.sp),
      ),
    );
  }
}
