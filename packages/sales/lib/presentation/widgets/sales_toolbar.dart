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
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onCalculatorPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ToolbarIconButton(icon: Icons.tune_rounded, onPressed: onTunePressed),
        SizedBox(width: AppSpacing.sm.w),
        _CategoryDropdown(
          label: selectedCategoryLabel,
          categories: categories,
          selectedCategoryId: selectedCategoryId,
          onSelected: onCategorySelected,
        ),
        SizedBox(width: AppSpacing.sm.w),
        _ToolbarIconButton(
          icon: Icons.notifications_none_rounded,
          badgeCount: lowStockCount,
          onPressed: onNotificationsPressed,
        ),
        SizedBox(width: AppSpacing.sm.w),
        _ToolbarIconButton(
          icon: Icons.calculate_outlined,
          onPressed: onCalculatorPressed,
        ),
        SizedBox(width: AppSpacing.md.w),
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
    this.badgeCount = 0,
    this.onPressed,
  });

  final IconData icon;
  final int badgeCount;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      width: 40.w,
      height: 40.w,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
          ),
        ),
        child: Icon(icon, size: 18.sp, color: AppColors.onSurface),
      ),
    );

    if (badgeCount <= 0) {
      return button;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          top: -4.h,
          right: -4.w,
          child: Container(
            constraints: BoxConstraints(minWidth: 16.w, minHeight: 16.w),
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(AppRadius.pill.r),
              border: Border.all(color: AppColors.surface, width: 1),
            ),
            alignment: Alignment.center,
            child: Text(
              badgeCount > 99 ? '99+' : '$badgeCount',
              style: AppTypography.captionM.copyWith(
                color: AppColors.onPrimary,
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({
    required this.label,
    required this.categories,
    required this.selectedCategoryId,
    this.onSelected,
  });

  final String label;
  final List<CategoryEntity> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?>? onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      onSelected: onSelected,
      offset: Offset(0, 44.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
      ),
      itemBuilder: (context) => [
        const PopupMenuItem<String?>(value: null, child: Text('ทั้งหมด')),
        for (final category in categories)
          PopupMenuItem<String?>(
            value: category.id,
            child: Text(category.name),
          ),
      ],
      child: Container(
        height: 40.h,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm.r),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_list_rounded,
              size: 16.sp,
              color: AppColors.onSurface,
            ),
            SizedBox(width: AppSpacing.sm.w),
            Text(label, style: AppTypography.bodyM),
            SizedBox(width: AppSpacing.sm.w),
            Icon(Icons.keyboard_arrow_down_rounded, size: 18.sp),
          ],
        ),
      ),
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
    return Container(
      height: 40.h,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppRadius.sm.r),
                bottomLeft: Radius.circular(AppRadius.sm.r),
              ),
            ),
            child: Icon(Icons.search, size: 18.sp, color: AppColors.onPrimary),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.done,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: AppTypography.bodyM,
              decoration: InputDecoration(
                hintText: 'สแกนบาร์โค้ด หรือค้นหาชื่อสินค้า',
                hintStyle: AppTypography.bodyM.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 12.sp,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md.w,
                ),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
