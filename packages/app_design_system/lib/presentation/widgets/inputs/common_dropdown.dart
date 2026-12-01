import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/common_theme.dart';

enum CommonDropdownSize { s, m, l }

class CommonDropdownOption<T> {
  const CommonDropdownOption({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

class CommonDropdown<T> extends StatelessWidget {
  const CommonDropdown({
    super.key,
    required this.items,
    this.value,
    this.label,
    this.hintText,
    this.onChanged,
    this.enabled = true,
    this.size = CommonDropdownSize.m,
  });

  final List<CommonDropdownOption<T>> items;
  final T? value;
  final String? label;
  final String? hintText;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final CommonDropdownSize size;

  double get _verticalPadding => switch (size) {
        CommonDropdownSize.s => AppSpacing.sm.h,
        CommonDropdownSize.m => AppSpacing.md.h,
        CommonDropdownSize.l => AppSpacing.lg.h,
      };

  double get _fontSize => switch (size) {
        CommonDropdownSize.s => 12.sp,
        CommonDropdownSize.m => 14.sp,
        CommonDropdownSize.l => 16.sp,
      };

  double get _iconSize => switch (size) {
        CommonDropdownSize.s => 20.sp,
        CommonDropdownSize.m => 24.sp,
        CommonDropdownSize.l => 28.sp,
      };

  @override
  Widget build(BuildContext context) {
    final commonTheme = context.commonTheme;
    final isEnabled = enabled && onChanged != null;
    final textStyle = AppTypography.bodyM.copyWith(fontSize: _fontSize);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.captionM.copyWith(
              color: commonTheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
        ],
        DropdownButtonFormField<T>(
          key: ValueKey<T?>(value),
          initialValue: _resolvedValue,
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item.value,
                  child: Text(
                    item.label,
                    style: textStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: isEnabled ? onChanged : null,
          isExpanded: true,
          hint: hintText == null
              ? null
              : Text(
                  hintText!,
                  style: textStyle.copyWith(
                    color: commonTheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
          style: textStyle.copyWith(
            color: isEnabled
                ? AppColors.onSurface
                : commonTheme.onSurfaceVariant,
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: isEnabled
                ? AppColors.neutralDarkDark
                : commonTheme.onSurfaceVariant,
            size: _iconSize,
          ),
          dropdownColor: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          menuMaxHeight: 320.h,
          decoration: InputDecoration(
            filled: true,
            fillColor: isEnabled
                ? AppColors.neutralLightLight
                : AppColors.neutralLightMedium,
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md.w,
              vertical: _verticalPadding,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              borderSide: BorderSide(color: commonTheme.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              borderSide: BorderSide(color: commonTheme.outline),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              borderSide: BorderSide(color: commonTheme.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              borderSide: BorderSide(color: commonTheme.primary, width: 1.5.w),
            ),
          ),
        ),
      ],
    );
  }

  T? get _resolvedValue {
    if (value == null) {
      return null;
    }

    final hasValue = items.any((item) => item.value == value);
    return hasValue ? value : null;
  }
}

/// Compact chip-style dropdown (toolbar / filters) backed by [PopupMenuButton].
///
/// Values are wrapped so a `null` option (e.g. "ทั้งหมด") still fires
/// [onSelected] — raw `PopupMenuItem(value: null)` is ignored by Flutter.
class CommonPopupDropdown<T> extends StatelessWidget {
  const CommonPopupDropdown({
    super.key,
    required this.items,
    required this.label,
    this.value,
    this.onSelected,
    this.leadingIcon,
    this.size = CommonDropdownSize.m,
    this.enabled = true,
  });

  final List<CommonDropdownOption<T>> items;
  final String label;
  final T? value;
  final ValueChanged<T>? onSelected;
  final IconData? leadingIcon;
  final CommonDropdownSize size;
  final bool enabled;

  double get _height => switch (size) {
        CommonDropdownSize.s => 32.h,
        CommonDropdownSize.m => 40.h,
        CommonDropdownSize.l => 48.h,
      };

  double get _fontSize => switch (size) {
        CommonDropdownSize.s => 12.sp,
        CommonDropdownSize.m => 14.sp,
        CommonDropdownSize.l => 16.sp,
      };

  double get _iconSize => switch (size) {
        CommonDropdownSize.s => 14.sp,
        CommonDropdownSize.m => 16.sp,
        CommonDropdownSize.l => 20.sp,
      };

  double get _chevronSize => switch (size) {
        CommonDropdownSize.s => 16.sp,
        CommonDropdownSize.m => 18.sp,
        CommonDropdownSize.l => 22.sp,
      };

  double get _menuOffset => _height + 4.h;

  _PopupEntry<T>? get _initialEntry {
    for (final item in items) {
      if (item.value == value) {
        return _PopupEntry<T>(item.value);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_PopupEntry<T>>(
      enabled: enabled && onSelected != null,
      onSelected: (entry) => onSelected?.call(entry.value),
      initialValue: _initialEntry,
      offset: Offset(0, _menuOffset),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
      ),
      itemBuilder: (context) => [
        for (final item in items)
          PopupMenuItem<_PopupEntry<T>>(
            value: _PopupEntry<T>(item.value),
            child: Text(
              item.label,
              style: AppTypography.bodyM.copyWith(fontSize: _fontSize),
            ),
          ),
      ],
      child: Container(
        height: _height,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm.r),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                size: _iconSize,
                color: AppColors.onSurface,
              ),
              SizedBox(width: AppSpacing.sm.w),
            ],
            Text(
              label,
              style: AppTypography.bodyM.copyWith(fontSize: _fontSize),
            ),
            SizedBox(width: AppSpacing.sm.w),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: _chevronSize,
            ),
          ],
        ),
      ),
    );
  }
}

@immutable
class _PopupEntry<T> {
  const _PopupEntry(this.value);

  final T value;

  @override
  bool operator ==(Object other) =>
      other is _PopupEntry<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
