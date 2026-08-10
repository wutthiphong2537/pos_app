import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/common_theme.dart';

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
  });

  final List<CommonDropdownOption<T>> items;
  final T? value;
  final String? label;
  final String? hintText;
  final ValueChanged<T?>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final commonTheme = context.commonTheme;
    final isEnabled = enabled && onChanged != null;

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
                    style: AppTypography.bodyM,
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
                  style: AppTypography.bodyM.copyWith(
                    color: commonTheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
          style: AppTypography.bodyM.copyWith(
            color: isEnabled
                ? AppColors.onSurface
                : commonTheme.onSurfaceVariant,
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: isEnabled
                ? AppColors.neutralDarkDark
                : commonTheme.onSurfaceVariant,
            size: 24.sp,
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
              vertical: AppSpacing.md.h,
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
