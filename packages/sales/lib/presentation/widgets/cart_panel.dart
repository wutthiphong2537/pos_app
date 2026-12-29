import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:products/products.dart';

import '../../domain/customer_group.dart';
import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/laundry/laundry_math.dart';
import '../../domain/promotions/promotion_engine.dart';

class CartPanel extends StatefulWidget {
  const CartPanel({
    super.key,
    required this.items,
    required this.totalAmount,
    required this.listSubtotal,
    required this.promoDiscount,
    required this.onRemove,
    required this.onIncrease,
    required this.onDecrease,
    required this.onEdit,
    required this.onPay,
    this.customer,
    this.onSelectCustomer,
    this.onClearCustomer,
    this.showImages = true,
    this.onShowImagesChanged,
    this.isCheckoutLoading = false,
    this.appliedPromotions = const [],
    this.manualDiscount = 0,
    this.lineManualDiscount = 0,
    this.billManualDiscount = 0,
    this.manualDiscountEnabled = true,
    this.lineDiscountByProductId = const {},
    this.onLineDiscount,
    this.onBillDiscount,
    this.couponDiscount = 0,
    this.couponName,
    this.couponCode,
    this.onApplyCoupon,
    this.onClearCoupon,
    this.laundryCards = const [],
    this.laundryEnabledProductIds = const {},
    this.onUseLaundryReward,
  });

  final List<CartItemEntity> items;
  final double totalAmount;
  final double listSubtotal;
  final double promoDiscount;
  final List<AppliedPromotion> appliedPromotions;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onIncrease;
  final ValueChanged<String> onDecrease;
  final ValueChanged<CartItemEntity> onEdit;
  final VoidCallback onPay;
  final CartCustomerEntity? customer;
  final VoidCallback? onSelectCustomer;
  final VoidCallback? onClearCustomer;
  final bool showImages;
  final ValueChanged<bool>? onShowImagesChanged;
  final bool isCheckoutLoading;
  final double manualDiscount;
  final double lineManualDiscount;
  final double billManualDiscount;
  final bool manualDiscountEnabled;
  final Map<String, double> lineDiscountByProductId;
  final ValueChanged<CartItemEntity>? onLineDiscount;
  final VoidCallback? onBillDiscount;
  final double couponDiscount;
  final String? couponName;
  final String? couponCode;
  final VoidCallback? onApplyCoupon;
  final VoidCallback? onClearCoupon;
  final List<LaundryCardView> laundryCards;
  final Set<String> laundryEnabledProductIds;
  final ValueChanged<LaundryCardView>? onUseLaundryReward;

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
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TotalsHeader(
            listSubtotal: widget.listSubtotal,
            promoDiscount: widget.promoDiscount,
            totalAmount: widget.totalAmount,
            appliedPromotions: widget.appliedPromotions,
            lineManualDiscount: widget.lineManualDiscount,
            billManualDiscount: widget.billManualDiscount,
            couponDiscount: widget.couponDiscount,
            couponName: widget.couponName,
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
                if (widget.manualDiscountEnabled) ...[
                  CommonIconButton(
                    icon: Icons.discount_outlined,
                    variant: widget.billManualDiscount > 0
                        ? CommonIconButtonVariant.primary
                        : CommonIconButtonVariant.secondary,
                    tooltip: widget.billManualDiscount > 0
                        ? 'แก้ส่วนลดท้ายบิล (-${widget.billManualDiscount.toStringAsFixed(2)})'
                        : 'ลดท้ายบิล',
                    onPressed: widget.items.isEmpty
                        ? null
                        : widget.onBillDiscount,
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                ],
                CommonIconButton(
                  icon: Icons.confirmation_number_outlined,
                  variant: widget.couponDiscount > 0
                      ? CommonIconButtonVariant.primary
                      : CommonIconButtonVariant.secondary,
                  tooltip: widget.couponDiscount > 0
                      ? 'คูปอง ${widget.couponCode ?? ''} (-${widget.couponDiscount.toStringAsFixed(2)})'
                      : 'ใช้คูปอง',
                  onPressed: widget.items.isEmpty ? null : widget.onApplyCoupon,
                ),
                if (widget.couponDiscount > 0) ...[
                  SizedBox(width: AppSpacing.xs.w),
                  CommonIconButton(
                    icon: Icons.close,
                    variant: CommonIconButtonVariant.tertiary,
                    foregroundColor: AppColors.error,
                    tooltip: 'เอาคูปองออก',
                    onPressed: widget.onClearCoupon,
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md.w,
              0,
              AppSpacing.md.w,
              AppSpacing.sm.h,
            ),
            child: _CustomerRow(
              customer: widget.customer,
              onSelect: widget.onSelectCustomer,
              onClear: widget.onClearCustomer,
            ),
          ),
          if (widget.customer != null && widget.laundryCards.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md.w,
                0,
                AppSpacing.md.w,
                AppSpacing.sm.h,
              ),
              child: _LaundryCartCards(
                cards: widget.laundryCards,
                items: widget.items,
                enabledProductIds: widget.laundryEnabledProductIds,
                onUseReward: widget.onUseLaundryReward,
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md.w,
              0,
              AppSpacing.md.w,
              AppSpacing.sm.h,
            ),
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
                        widget.onPay();
                      }
                      return null;
                    },
                  ),
                },
                child: widget.isCheckoutLoading
                    ? SizedBox(
                        height: 48.h,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : _PaymentSection(
                        enabled: widget.items.isNotEmpty,
                        onPay: widget.onPay,
                      ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${widget.items.length} รายการ | $_totalPieces ชิ้น',
                    style: AppTypography.captionM.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  'รูป',
                  style: AppTypography.captionM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                CommonSwitch(
                  value: widget.showImages,
                  onChanged: widget.onShowImagesChanged,
                  size: CommonSwitchSize.s,
                ),
              ],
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
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md.w,
                      ),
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
                          showImage: widget.showImages,
                          onRemove: () => widget.onRemove(item.productId),
                          onIncrease: () => widget.onIncrease(item.productId),
                          onDecrease: () => widget.onDecrease(item.productId),
                          lineDiscount:
                              widget.lineDiscountByProductId[item.productId] ??
                              0,
                          onEdit: () => widget.onEdit(item),
                          onDiscount: widget.manualDiscountEnabled
                              ? () => widget.onLineDiscount?.call(item)
                              : null,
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
    required this.listSubtotal,
    required this.promoDiscount,
    required this.totalAmount,
    required this.appliedPromotions,
    required this.lineManualDiscount,
    required this.billManualDiscount,
    required this.couponDiscount,
    this.couponName,
    required this.isExpanded,
    required this.onToggle,
  });

  final double listSubtotal;
  final double promoDiscount;
  final double totalAmount;
  final List<AppliedPromotion> appliedPromotions;
  final double lineManualDiscount;
  final double billManualDiscount;
  final double couponDiscount;
  final String? couponName;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final totalDiscount =
        promoDiscount +
        couponDiscount +
        lineManualDiscount +
        billManualDiscount;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.w,
        AppSpacing.md.h,
        AppSpacing.md.w,
        AppSpacing.sm.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SummaryRow(label: 'รวม', value: listSubtotal),
          if (totalDiscount > 0) ...[
            SizedBox(height: AppSpacing.sm.h),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm.w + 4.w,
                vertical: AppSpacing.sm.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(AppRadius.sm.r),
              ),
              child: Column(
                children: [
                  _DiscountRow(
                    label: 'ส่วนลดรวม',
                    value: totalDiscount,
                    emphasized: true,
                  ),
                  for (final promo in appliedPromotions)
                    _DiscountRow(
                      icon: Icons.local_offer_outlined,
                      label: promo.name,
                      value: promo.discountBaht,
                    ),
                  if (couponDiscount > 0)
                    _DiscountRow(
                      icon: Icons.confirmation_number_outlined,
                      label: couponName == null || couponName!.isEmpty
                          ? 'คูปอง'
                          : 'คูปอง · ${couponName!}',
                      value: couponDiscount,
                    ),
                  if (lineManualDiscount > 0)
                    _DiscountRow(
                      icon: Icons.percent,
                      label: 'ลดมือรายชิ้น',
                      value: lineManualDiscount,
                    ),
                  if (billManualDiscount > 0)
                    _DiscountRow(
                      icon: Icons.discount_outlined,
                      label: 'ลดมือท้ายบิล',
                      value: billManualDiscount,
                    ),
                ],
              ),
            ),
          ],
          SizedBox(height: AppSpacing.xs.h),
          const _SummaryRow(label: 'VAT', value: 0, muted: true),
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
            child: const Divider(height: 1, color: AppColors.outline),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'รวมสุทธิ',
                      style: AppTypography.actionM.copyWith(
                        color: AppColors.onSurface,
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
              CommonIconButton(
                icon: isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                variant: CommonIconButtonVariant.tertiary,
                foregroundColor: AppColors.onSurfaceVariant,
                onPressed: onToggle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.muted = false,
  });

  final String label;
  final double value;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: (muted ? AppTypography.captionM : AppTypography.bodyM)
              .copyWith(color: AppColors.onSurfaceVariant),
        ),
        const Spacer(),
        Text(
          value.toStringAsFixed(2),
          style: muted
              ? AppTypography.captionM.copyWith(
                  color: AppColors.onSurfaceVariant,
                )
              : AppTypography.bodyM.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
        ),
      ],
    );
  }
}

class _DiscountRow extends StatelessWidget {
  const _DiscountRow({
    required this.label,
    required this.value,
    this.icon,
    this.emphasized = false,
  });

  final String label;
  final double value;
  final IconData? icon;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final color = emphasized
        ? AppColors.successDark
        : AppColors.onSurfaceVariant;
    final style = emphasized
        ? AppTypography.actionM.copyWith(color: AppColors.successDark)
        : AppTypography.captionM.copyWith(color: color);

    return Padding(
      padding: EdgeInsets.only(top: emphasized ? 0 : AppSpacing.xs.h),
      child: Row(
        children: [
          if (icon != null) ...[
            SizedBox(width: AppSpacing.xs.w),
            Icon(icon, size: 14.sp, color: color),
            SizedBox(width: AppSpacing.xs.w),
          ],
          Expanded(
            child: Text(
              label,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Text('-${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}

class _PaymentSection extends StatelessWidget {
  const _PaymentSection({required this.enabled, required this.onPay});

  final bool enabled;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    return CommonButton(
      label: 'ชำระเงิน (F12)',
      onPressed: enabled ? onPay : null,
    );
  }
}

class _CartLineItem extends StatelessWidget {
  const _CartLineItem({
    required this.index,
    required this.item,
    required this.showImage,
    required this.onRemove,
    required this.onIncrease,
    required this.onDecrease,
    required this.onEdit,
    this.lineDiscount = 0,
    this.onDiscount,
  });

  final int index;
  final CartItemEntity item;
  final bool showImage;
  final VoidCallback onRemove;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onEdit;
  final double lineDiscount;
  final VoidCallback? onDiscount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showImage) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm.r),
                  child: SizedBox(
                    width: 44.w,
                    height: 44.w,
                    child: ProductThumbnail(
                      imageLocalPath: item.imageLocalPath,
                      imageUrl: item.imageUrl,
                      placeholderLabel: item.productName,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.sm.w),
              ],
              Expanded(
                child: Text(
                  '$index. ${item.productName}',
                  style: AppTypography.bodyM.copyWith(fontSize: 13.sp),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: AppSpacing.xs.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.subtotal.toStringAsFixed(2),
                    style: AppTypography.headingH4.copyWith(fontSize: 14.sp),
                  ),
                  if (lineDiscount > 0)
                    Text(
                      '-${lineDiscount.toStringAsFixed(2)}',
                      style: AppTypography.captionM.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  if (item.laundryFreeQuantity > 0)
                    Text(
                      'ฟรี ${item.laundryFreeQuantity}',
                      style: AppTypography.captionM.copyWith(
                        color: AppColors.selectedOnSurface,
                      ),
                    ),
                ],
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs.h),
          Row(
            children: [
              CommonIconButton(
                icon: Icons.delete_outline,
                size: CommonIconButtonSize.s,
                borderWidth: 0.5,
                foregroundColor: AppColors.error,
                onPressed: onRemove,
              ),
              SizedBox(width: AppSpacing.xs.w),
              CommonIconButton(
                icon: Icons.edit_outlined,
                size: CommonIconButtonSize.s,
                borderWidth: 0.5,
                foregroundColor: AppColors.onSurfaceVariant,
                onPressed: onEdit,
              ),
              if (onDiscount != null) ...[
                SizedBox(width: AppSpacing.xs.w),
                CommonIconButton(
                  icon: Icons.percent,
                  size: CommonIconButtonSize.s,
                  borderWidth: 0.5,
                  tooltip: 'ลดรายชิ้น',
                  foregroundColor: AppColors.onSurfaceVariant,
                  onPressed: onDiscount,
                ),
              ],
              const Spacer(),
              _QuantityStepper(
                quantity: item.quantity,
                onDecrease: onDecrease,
                onIncrease: onIncrease,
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
    required this.onDecrease,
    this.onIncrease,
  });

  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CommonIconButton(
          icon: Icons.remove,
          size: CommonIconButtonSize.s,
          borderWidth: 0.5,
          onPressed: onDecrease,
        ),
        Container(
          constraints: BoxConstraints(minWidth: 28.w),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs.w),
          child: Text(
            '$quantity',
            style: AppTypography.headingH4.copyWith(fontSize: 13.sp),
            textAlign: TextAlign.center,
          ),
        ),
        CommonIconButton(
          icon: Icons.add,
          size: CommonIconButtonSize.s,
          borderWidth: 0.5,
          onPressed: onIncrease,
        ),
      ],
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({required this.customer, this.onSelect, this.onClear});

  final CartCustomerEntity? customer;
  final VoidCallback? onSelect;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: customer == null
              ? Text('ยังไม่ได้เลือกสมาชิก', style: AppTypography.bodyS)
              : Text(
                  '${customer!.code} · ${customer!.name} · ${customerGroupLabel(customer!.customerGroup)} · แต้ม ${customer!.pointsBalance}',
                  style: AppTypography.bodyS.copyWith(
                    color: AppColors.selectedOnSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
        CommonButton(
          label: customer == null ? 'เลือกสมาชิก' : 'เปลี่ยน',
          expand: false,
          variant: CommonButtonVariant.tertiary,
          onPressed: onSelect,
        ),
        if (customer != null)
          CommonIconButton(
            icon: Icons.close,
            size: CommonIconButtonSize.s,
            variant: CommonIconButtonVariant.tertiary,
            tooltip: 'ล้างสมาชิก',
            foregroundColor: AppColors.onSurfaceVariant,
            onPressed: onClear,
          ),
      ],
    );
  }
}

class _LaundryCartCards extends StatelessWidget {
  const _LaundryCartCards({
    required this.cards,
    required this.items,
    required this.enabledProductIds,
    this.onUseReward,
  });

  final List<LaundryCardView> cards;
  final List<CartItemEntity> items;
  final Set<String> enabledProductIds;
  final ValueChanged<LaundryCardView>? onUseReward;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.xs.h),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.outline),
                borderRadius: BorderRadius.circular(AppRadius.sm.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.sm.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(card.name, style: AppTypography.bodyS),
                    Text(card.progressLabel, style: AppTypography.captionM),
                    if (card.pendingStamps > 0)
                      Text(
                        'รอซิงค์ ${card.pendingStamps} ตรา',
                        style: AppTypography.captionM,
                      ),
                    if (card.rewards > 0)
                      Builder(
                        builder: (context) {
                          final used = items
                              .where(
                                (entry) =>
                                    entry.laundryCardProductId ==
                                        card.productId ||
                                    (entry.productId == card.rewardProductId &&
                                        entry.laundryCardProductId == null &&
                                        entry.productId == card.productId),
                              )
                              .fold<int>(
                                0,
                                (sum, entry) =>
                                    sum +
                                    entry.laundryFreeQuantity ~/
                                        (entry.laundryRewardQuantity < 1
                                            ? 1
                                            : entry.laundryRewardQuantity),
                              );
                          return CommonButton(
                            label: used > 0
                                ? 'ใช้สิทธิ์แล้ว $used'
                                : 'ใช้สิทธิ์ ได้ ${card.rewardLabel}',
                            expand: false,
                            variant: CommonButtonVariant.secondary,
                            onPressed: onUseReward == null
                                ? null
                                : () => onUseReward!(card),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
