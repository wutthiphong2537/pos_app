import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:products/products.dart';

class SalesToolbar extends StatelessWidget {
  const SalesToolbar({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
    required this.categories,
    this.selectedCategoryId,
    this.selectedCategoryLabel = 'ทั้งหมด',
    this.lowStockCount = 0,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onCategorySelected,
    this.onTunePressed,
    this.onQuickKeysPressed,
    this.onNotificationsPressed,
    this.onCalculatorPressed,
  });

  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final List<CategoryEntity> categories;
  final String? selectedCategoryId;
  final String selectedCategoryLabel;
  final int lowStockCount;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final ValueChanged<String?>? onCategorySelected;
  final VoidCallback? onTunePressed;
  final VoidCallback? onQuickKeysPressed;
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onCalculatorPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ToolbarIconButton(
          icon: Icons.tune_rounded,
          hue: 'teal',
          tooltip: 'ตั้งค่าด่วน',
          onPressed: onTunePressed,
        ),
        SizedBox(width: AppSpacing.sm.w),
        CommonPopupDropdown<String?>(
          label: selectedCategoryLabel,
          value: selectedCategoryId,
          leadingIcon: Icons.filter_list_rounded,
          size: CommonDropdownSize.l,
          palette: Pastel.of('blue'),
          onSelected: onCategorySelected,
          items: [
            const CommonDropdownOption<String?>(value: null, label: 'ทั้งหมด'),
            for (final category in categories)
              CommonDropdownOption<String?>(
                value: category.id,
                label: category.name,
              ),
          ],
        ),
        SizedBox(width: AppSpacing.sm.w),
        _ToolbarIconButton(
          icon: Icons.bolt_rounded,
          hue: 'orange',
          tooltip: 'จัดเรียงสินค้าลัด',
          onPressed: onQuickKeysPressed,
        ),
        SizedBox(width: AppSpacing.sm.w),
        _ToolbarIconButton(
          icon: Icons.notifications_rounded,
          hue: 'pink',
          tooltip: 'แจ้งเตือนสต็อกใกล้หมด',
          badgeCount: lowStockCount,
          onPressed: onNotificationsPressed,
        ),
        SizedBox(width: AppSpacing.sm.w),
        _ToolbarIconButton(
          icon: Icons.calculate_rounded,
          hue: 'purple',
          tooltip: 'เครื่องคิดเลข',
          onPressed: onCalculatorPressed,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _SalesSearchField(
            controller: searchController,
            focusNode: searchFocusNode,
            onChanged: onSearchChanged,
            onSubmitted: onSearchSubmitted,
          ),
        ),
      ],
    );
  }
}

class _ToolbarIconButton extends StatelessWidget {
  const _ToolbarIconButton({
    required this.icon,
    required this.hue,
    required this.tooltip,
    this.badgeCount = 0,
    this.onPressed,
  });

  final IconData icon;
  final String hue;
  final String tooltip;
  final int badgeCount;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final button = PastelIconButton(
      icon: icon,
      palette: Pastel.of(hue),
      tooltip: tooltip,
      size: 42,
      onPressed: onPressed,
    );

    if (badgeCount <= 0) {
      return button;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          top: -6.h,
          right: -6.w,
          child: IgnorePointer(
            child: PastelChip(
              label: badgeCount > 99 ? '99+' : '$badgeCount',
              background: PastelColors.danger,
              foreground: Colors.white,
              border: Colors.white,
              fontSize: 9.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _SalesSearchField extends StatelessWidget {
  const _SalesSearchField({
    required this.controller,
    required this.focusNode,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final palette = Pastel.of('orange');
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) => Container(
        height: 42.w,
        padding: EdgeInsets.only(left: 5.w),
        decoration: BoxDecoration(
          color: PastelColors.surface,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: Pastel.shadow(palette, alpha: 0.1, blur: 10, dy: 4),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: focusNode.hasFocus ? palette.accent : palette.slotBorder,
            width: focusNode.hasFocus ? 2 : 1,
          ),
        ),
        child: child,
      ),
      child: Row(
        children: [
          PastelIconTile(
            palette: palette,
            icon: Icons.search_rounded,
            size: 32,
          ),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.done,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              cursorColor: palette.accentDark,
              style: AppTypography.bodyM.copyWith(color: PastelColors.ink),
              decoration: InputDecoration(
                hintText: 'สแกนบาร์โค้ด หรือค้นหาชื่อสินค้า',
                hintMaxLines: 1,
                hintStyle: AppTypography.bodyM.copyWith(
                  color: PastelColors.muted,
                  fontSize: 12.sp,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
