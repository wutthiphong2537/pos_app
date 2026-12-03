import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:products/products.dart';

import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/payment_method.dart';

class CartPanel extends StatefulWidget {
  const CartPanel({
    super.key,
    required this.items,
    required this.totalAmount,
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
  });

  final List<CartItemEntity> items;
  final double totalAmount;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onIncrease;
  final ValueChanged<String> onDecrease;
  final ValueChanged<CartItemEntity> onEdit;
  final ValueChanged<PaymentMethod> onPay;
  final CartCustomerEntity? customer;
  final VoidCallback? onSelectCustomer;
  final VoidCallback? onClearCustomer;
  final bool showImages;
  final ValueChanged<bool>? onShowImagesChanged;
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
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppShadows.card,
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
            child: _CustomerRow(
              customer: widget.customer,
              onSelect: widget.onSelectCustomer,
              onClear: widget.onClearCustomer,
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
                        widget.onPay(PaymentMethod.cash);
                      }
                      return null;
                    },
                  ),
                },
                child: widget.isCheckoutLoading
                    ? SizedBox(
                        height: 104.h,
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
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.w,
        AppSpacing.md.h,
        AppSpacing.md.w,
        AppSpacing.sm.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SummaryRow(label: 'รวม', value: totalAmount),
          SizedBox(height: AppSpacing.xs.h),
          const _SummaryRow(label: 'ส่วนลดรวม', value: 0),
          SizedBox(height: AppSpacing.xs.h),
          const _SummaryRow(label: 'VAT', value: 0),
          SizedBox(height: AppSpacing.sm.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: AppTypography.captionM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        Text(value.toStringAsFixed(2), style: AppTypography.bodyM),
      ],
    );
  }
}

class _PaymentSection extends StatelessWidget {
  const _PaymentSection({required this.enabled, required this.onPay});

  final bool enabled;
  final ValueChanged<PaymentMethod> onPay;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonButton(
          label: 'ชำระเงิน (F12)',
          onPressed: enabled ? () => onPay(PaymentMethod.cash) : null,
        ),
        SizedBox(height: AppSpacing.sm.h),
        Row(
          children: [
            Expanded(
              child: CommonButton(
                label: 'โอน',
                expand: true,
                variant: CommonButtonVariant.secondary,
                onPressed: enabled ? () => onPay(PaymentMethod.transfer) : null,
              ),
            ),
            SizedBox(width: AppSpacing.xs.w),
            Expanded(
              child: CommonButton(
                label: 'QR',
                expand: true,
                variant: CommonButtonVariant.secondary,
                onPressed:
                    enabled ? () => onPay(PaymentMethod.promptPay) : null,
              ),
            ),
            SizedBox(width: AppSpacing.xs.w),
            Expanded(
              child: CommonButton(
                label: 'บัตร',
                expand: true,
                variant: CommonButtonVariant.secondary,
                onPressed: enabled ? () => onPay(PaymentMethod.card) : null,
              ),
            ),
          ],
        ),
      ],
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
  });

  final int index;
  final CartItemEntity item;
  final bool showImage;
  final VoidCallback onRemove;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onEdit;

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
              Text(
                item.subtotal.toStringAsFixed(2),
                style: AppTypography.headingH4.copyWith(fontSize: 14.sp),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs.h),
          Row(
            children: [
              CommonIconButton(
                icon: Icons.delete_outline,
                size: CommonIconButtonSize.s,
                foregroundColor: AppColors.error,
                onPressed: onRemove,
              ),
              SizedBox(width: AppSpacing.xs.w),
              CommonIconButton(
                icon: Icons.edit_outlined,
                size: CommonIconButtonSize.s,
                foregroundColor: AppColors.onSurfaceVariant,
                onPressed: onEdit,
              ),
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
          onPressed: onIncrease,
        ),
      ],
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({
    required this.customer,
    this.onSelect,
    this.onClear,
  });

  final CartCustomerEntity? customer;
  final VoidCallback? onSelect;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: customer == null
              ? Text(
                  'ยังไม่ได้เลือกสมาชิก',
                  style: AppTypography.bodyS,
                )
              : Text(
                  '${customer!.code} · ${customer!.name} · แต้ม ${customer!.pointsBalance}',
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
