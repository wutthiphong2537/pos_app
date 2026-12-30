import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:products/products.dart';

import '../../domain/customer_group.dart';
import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/laundry/laundry_math.dart';
import '../../domain/promotions/promotion_engine.dart';
import 'cart_earn_points_row.dart';
import 'cart_reward_buttons.dart';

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
    this.pointsRedeemed = 0,
    this.pointsDiscount = 0,
    this.onRedeemPoints,
    this.onClearPoints,
    this.pointsToEarn,
    this.laundryCards = const [],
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
  final int pointsRedeemed;
  final double pointsDiscount;
  final VoidCallback? onRedeemPoints;
  final VoidCallback? onClearPoints;

  /// Points this bill will earn; `null` hides the preview.
  final int? pointsToEarn;
  final List<LaundryCardView> laundryCards;
  final ValueChanged<LaundryCardView>? onUseLaundryReward;

  @override
  State<CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends State<CartPanel> {
  bool _isExpanded = true;

  int get _totalPieces =>
      widget.items.fold<int>(0, (sum, item) => sum + item.quantity);

  Widget _section(Widget child) => Padding(
    padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, AppSpacing.sm.h),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final hasItems = widget.items.isNotEmpty;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: PastelColors.surface,
        border: Border(left: BorderSide(color: PastelColors.border)),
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
            pointsRedeemed: widget.pointsRedeemed,
            pointsDiscount: widget.pointsDiscount,
            pointsToEarn: widget.pointsToEarn,
            isExpanded: _isExpanded,
            onToggle: () => setState(() => _isExpanded = !_isExpanded),
          ),
          _section(
            Row(
              children: [
                if (widget.manualDiscountEnabled) ...[
                  PastelIconButton(
                    icon: Icons.discount_rounded,
                    palette: Pastel.of('pink'),
                    size: 38,
                    filled: widget.billManualDiscount > 0,
                    tooltip: widget.billManualDiscount > 0
                        ? 'แก้ส่วนลดท้ายบิล (-${widget.billManualDiscount.toStringAsFixed(2)})'
                        : 'ลดท้ายบิล',
                    onPressed: hasItems ? widget.onBillDiscount : null,
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                ],
                PastelIconButton(
                  icon: Icons.confirmation_number_rounded,
                  palette: Pastel.of('purple'),
                  size: 38,
                  filled: widget.couponDiscount > 0,
                  tooltip: widget.couponDiscount > 0
                      ? 'คูปอง ${widget.couponCode ?? ''} (-${widget.couponDiscount.toStringAsFixed(2)})'
                      : 'ใช้คูปอง',
                  onPressed: hasItems ? widget.onApplyCoupon : null,
                ),
                if (widget.couponDiscount > 0) ...[
                  SizedBox(width: AppSpacing.xs.w),
                  PastelIconButton(
                    icon: Icons.close_rounded,
                    danger: true,
                    size: 28,
                    tooltip: 'เอาคูปองออก',
                    onPressed: widget.onClearCoupon,
                  ),
                ],
                SizedBox(width: AppSpacing.sm.w),
                PastelIconButton(
                  icon: Icons.stars_rounded,
                  palette: Pastel.of('orange'),
                  size: 38,
                  filled: widget.pointsDiscount > 0,
                  tooltip: widget.pointsDiscount > 0
                      ? 'แก้แต้มที่ใช้ (-${widget.pointsDiscount.toStringAsFixed(2)})'
                      : 'ใช้แต้ม',
                  onPressed: hasItems ? widget.onRedeemPoints : null,
                ),
                if (widget.pointsDiscount > 0) ...[
                  SizedBox(width: AppSpacing.xs.w),
                  PastelIconButton(
                    icon: Icons.close_rounded,
                    danger: true,
                    size: 28,
                    tooltip: 'ยกเลิกการใช้แต้ม',
                    onPressed: widget.onClearPoints,
                  ),
                ],
              ],
            ),
          ),
          _section(
            _CustomerRow(
              customer: widget.customer,
              onSelect: widget.onSelectCustomer,
              onClear: widget.onClearCustomer,
            ),
          ),
          if (widget.customer != null &&
              widget.laundryCards.any((card) => card.rewards > 0))
            _section(
              CartRewardButtons(
                cards: widget.laundryCards,
                items: widget.items,
                onUseReward: widget.onUseLaundryReward,
              ),
            ),
          _section(
            Shortcuts(
              shortcuts: {
                LogicalKeySet(LogicalKeyboardKey.f12): const ActivateIntent(),
              },
              child: Actions(
                actions: {
                  ActivateIntent: CallbackAction<ActivateIntent>(
                    onInvoke: (_) {
                      if (!widget.isCheckoutLoading && hasItems) {
                        widget.onPay();
                      }
                      return null;
                    },
                  ),
                },
                child: widget.isCheckoutLoading
                    ? SizedBox(
                        height: 48.h,
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Pastel.of('orange').accent,
                          ),
                        ),
                      )
                    : _PaymentSection(enabled: hasItems, onPay: widget.onPay),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: 14.w, right: 6.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${widget.items.length} รายการ | $_totalPieces ชิ้น',
                    style: AppTypography.bodyS.copyWith(
                      color: PastelColors.muted,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  'รูป',
                  style: AppTypography.bodyS.copyWith(
                    color: PastelColors.muted,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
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
          SizedBox(height: AppSpacing.xs.h),
          if (_isExpanded)
            Expanded(
              child: widget.items.isEmpty
                  ? const _EmptyCart()
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
                      itemCount: widget.items.length,
                      separatorBuilder: (_, _) => SizedBox(height: 6.h),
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

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final palette = Pastel.of('orange');
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              decoration: BoxDecoration(
                gradient: Pastel.surface(palette),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shopping_basket_rounded,
                size: 30.sp,
                color: palette.accent,
              ),
            ),
            SizedBox(height: AppSpacing.sm.h),
            Text(
              'ยังไม่มีรายการ',
              style: AppTypography.bodyM.copyWith(color: PastelColors.muted),
            ),
          ],
        ),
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
    required this.pointsRedeemed,
    required this.pointsDiscount,
    this.pointsToEarn,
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
  final int pointsRedeemed;
  final double pointsDiscount;
  final int? pointsToEarn;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = Pastel.of('orange');
    final saving = Pastel.of('green');
    final totalDiscount =
        promoDiscount +
        couponDiscount +
        lineManualDiscount +
        billManualDiscount +
        pointsDiscount;

    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 10.h),
      child: PastelCard(
        palette: palette,
        radius: 18,
        padding: EdgeInsets.fromLTRB(14.w, 10.h, 12.w, 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SummaryRow(label: 'รวม', value: listSubtotal, palette: palette),
            if (totalDiscount > 0) ...[
              SizedBox(height: 6.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: saving.slotBg,
                  borderRadius: BorderRadius.circular(AppRadius.md.r),
                  border: Border.all(color: saving.slotBorder),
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
                        icon: Icons.local_offer_rounded,
                        label: promo.name,
                        value: promo.discountBaht,
                      ),
                    if (couponDiscount > 0)
                      _DiscountRow(
                        icon: Icons.confirmation_number_rounded,
                        label: couponName == null || couponName!.isEmpty
                            ? 'คูปอง'
                            : 'คูปอง · ${couponName!}',
                        value: couponDiscount,
                      ),
                    if (lineManualDiscount > 0)
                      _DiscountRow(
                        icon: Icons.percent_rounded,
                        label: 'ลดมือรายชิ้น',
                        value: lineManualDiscount,
                      ),
                    if (billManualDiscount > 0)
                      _DiscountRow(
                        icon: Icons.discount_rounded,
                        label: 'ลดมือท้ายบิล',
                        value: billManualDiscount,
                      ),
                    if (pointsDiscount > 0)
                      _DiscountRow(
                        icon: Icons.stars_rounded,
                        label: 'ใช้ $pointsRedeemed แต้ม',
                        value: pointsDiscount,
                      ),
                  ],
                ),
              ),
              SizedBox(height: 4.h),
            ],
            _SummaryRow(label: 'VAT', value: 0, palette: palette, muted: true),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              child: Divider(height: 1, color: palette.slotBorder),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'รวมสุทธิ',
                        style: AppTypography.actionM.copyWith(
                          color: palette.ink,
                          height: 1.4,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${totalAmount.toStringAsFixed(2)} ฿',
                          maxLines: 1,
                          style: AppTypography.displayTitle.copyWith(
                            color: palette.accentDark,
                            fontSize: 26.sp,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: Colors.white.withValues(alpha: 0.8),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onToggle,
                    child: SizedBox(
                      width: 32.w,
                      height: 32.w,
                      child: Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 20.sp,
                        color: palette.accentDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (pointsToEarn != null) ...[
              SizedBox(height: 6.h),
              CartEarnPointsRow(points: pointsToEarn!),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.palette,
    this.muted = false,
  });

  final String label;
  final double value;
  final StampCardPalette palette;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodyM.copyWith(
      fontSize: muted ? 11.sp : 13.sp,
      color: palette.muted,
    );
    return Row(
      children: [
        Text(label, style: style),
        const Spacer(),
        Text(
          value.toStringAsFixed(2),
          style: muted
              ? style
              : style.copyWith(color: palette.ink, fontWeight: FontWeight.w600),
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
    final palette = Pastel.of('green');
    final color = emphasized ? palette.accentDark : palette.muted;
    final style = AppTypography.bodyS.copyWith(
      color: color,
      fontSize: emphasized ? 12.sp : 11.sp,
      fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
    );

    return Padding(
      padding: EdgeInsets.only(top: emphasized ? 0 : 2.h),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.sp, color: palette.accent),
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
    final palette = Pastel.of('orange');
    final radius = BorderRadius.circular(14.r);
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: enabled
            ? Pastel.shadow(palette, alpha: 0.3, blur: 12, dy: 5)
            : null,
      ),
      child: FilledButton.icon(
        onPressed: enabled ? onPay : null,
        style: FilledButton.styleFrom(
          backgroundColor: Pastel.fill(palette),
          foregroundColor: Colors.white,
          disabledBackgroundColor: PastelColors.disabledBg,
          disabledForegroundColor: PastelColors.disabledInk,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
        icon: Icon(Icons.payments_rounded, size: 20.sp),
        label: Text(
          'ชำระเงิน (F12)',
          style: AppTypography.actionM.copyWith(
            fontSize: 14.sp,
            height: 1.4,
            color: enabled ? Colors.white : PastelColors.disabledInk,
          ),
        ),
      ),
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
    final palette = Pastel.forKey(item.productId);
    final discount = Pastel.of('pink');
    final reward = Pastel.of('purple');
    return Container(
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: PastelColors.page,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: PastelColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showImage) ...[
                SizedBox(
                  width: 40.w,
                  height: 40.w,
                  child: ProductThumbnail(
                    imageLocalPath: item.imageLocalPath,
                    imageUrl: item.imageUrl,
                    borderRadius: BorderRadius.circular(10.r),
                    placeholder: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: Pastel.surface(palette),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        Icons.shopping_bag_rounded,
                        size: 18.sp,
                        color: palette.accent,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.sm.w),
              ],
              Expanded(
                child: Text(
                  '$index. ${item.productName}',
                  style: AppTypography.bodyM.copyWith(
                    fontSize: 12.5.sp,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: PastelColors.ink,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 6.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.subtotal.toStringAsFixed(2),
                    style: AppTypography.headingH4.copyWith(
                      fontSize: 13.5.sp,
                      height: 1.35,
                      color: PastelColors.ink,
                    ),
                  ),
                  if (lineDiscount > 0)
                    PastelChip(
                      label: '-${lineDiscount.toStringAsFixed(2)}',
                      background: discount.bgFrom,
                      foreground: discount.accentDark,
                    ),
                  if (item.laundryFreeQuantity > 0)
                    PastelChip(
                      label: 'ฟรี ${item.laundryFreeQuantity}',
                      background: reward.bgFrom,
                      foreground: reward.accentDark,
                    ),
                ],
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              PastelIconButton(
                icon: Icons.delete_outline_rounded,
                danger: true,
                size: 28,
                tooltip: 'ลบรายการ',
                onPressed: onRemove,
              ),
              SizedBox(width: 6.w),
              PastelIconButton(
                icon: Icons.edit_rounded,
                palette: Pastel.of('blue'),
                size: 28,
                tooltip: 'แก้จำนวน',
                onPressed: onEdit,
              ),
              if (onDiscount != null) ...[
                SizedBox(width: 6.w),
                PastelIconButton(
                  icon: Icons.percent_rounded,
                  palette: discount,
                  size: 28,
                  filled: lineDiscount > 0,
                  tooltip: 'ลดรายชิ้น',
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
    final palette = Pastel.of('orange');
    return Container(
      decoration: BoxDecoration(
        color: palette.slotBg,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: palette.slotBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PastelIconButton(
            icon: Icons.remove_rounded,
            palette: palette,
            plain: true,
            size: 28,
            onPressed: onDecrease,
          ),
          Container(
            constraints: BoxConstraints(minWidth: 26.w),
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Text(
              '$quantity',
              style: AppTypography.headingH4.copyWith(
                fontSize: 13.sp,
                height: 1.3,
                color: palette.ink,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          PastelIconButton(
            icon: Icons.add_rounded,
            palette: palette,
            plain: true,
            size: 28,
            onPressed: onIncrease,
          ),
        ],
      ),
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
    final member = customer;
    final palette = Pastel.of(switch (member?.customerGroup) {
      null => 'teal',
      'farmer' => 'green',
      'villager' => 'teal',
      'student' => 'purple',
      _ => 'blue',
    });
    final points = Pastel.of('orange');
    final radius = BorderRadius.circular(14.r);

    return Material(
      color: palette.slotBg,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: palette.slotBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onSelect,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 46.h),
          child: Padding(
            padding: EdgeInsets.fromLTRB(8.w, 6.h, 6.w, 6.h),
            child: Row(
              children: [
                PastelIconTile(
                  palette: palette,
                  icon: member == null
                      ? Icons.person_add_alt_1_rounded
                      : Icons.person_rounded,
                  size: 30,
                ),
                SizedBox(width: AppSpacing.sm.w),
                Expanded(
                  child: member == null
                      ? Text(
                          'ยังไม่ได้เลือกสมาชิก',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyS.copyWith(
                            color: palette.muted,
                          ),
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(
                                text: member.name,
                                children: [
                                  TextSpan(
                                    text:
                                        '  ${customerGroupLabel(member.customerGroup)}',
                                    style: AppTypography.bodyS.copyWith(
                                      fontSize: 10.5.sp,
                                      color: palette.muted,
                                    ),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.actionM.copyWith(
                                fontSize: 13.sp,
                                height: 1.4,
                                color: palette.ink,
                              ),
                            ),
                            Row(
                              children: [
                                PastelChip(
                                  label: '${member.pointsBalance} แต้ม',
                                  background: points.bgMid,
                                  foreground: points.accentDark,
                                  border: points.slotBorder,
                                ),
                                SizedBox(width: 6.w),
                                Expanded(
                                  child: Text(
                                    member.code,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodyS.copyWith(
                                      fontSize: 10.5.sp,
                                      color: palette.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
                SizedBox(width: 6.w),
                PastelChip(
                  label: member == null ? 'เลือกสมาชิก' : 'เปลี่ยน',
                  background: Colors.white,
                  foreground: palette.accentDark,
                  border: palette.slotBorder,
                  fontSize: 11,
                ),
                if (member != null) ...[
                  SizedBox(width: 2.w),
                  PastelIconButton(
                    icon: Icons.close_rounded,
                    palette: palette,
                    plain: true,
                    size: 28,
                    tooltip: 'ล้างสมาชิก',
                    onPressed: onClear,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
