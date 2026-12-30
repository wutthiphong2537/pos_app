import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/stamp_card_palette.dart';

enum CommonDropdownSize { s, m, l }

class CommonDropdownOption<T> {
  const CommonDropdownOption({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

/// DreamsPOS select input — Figma `Input with Select` (node 149:132273).
class CommonDropdown<T> extends StatelessWidget {
  const CommonDropdown({
    super.key,
    required this.items,
    this.value,
    this.label,
    this.hintText,
    this.onChanged,
    this.enabled = true,
    this.isRequired = false,
    this.size = CommonDropdownSize.m,
  });

  final List<CommonDropdownOption<T>> items;
  final T? value;
  final String? label;
  final String? hintText;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final bool isRequired;
  final CommonDropdownSize size;

  double get _fieldHeight => switch (size) {
        CommonDropdownSize.s => 32.h,
        CommonDropdownSize.m => 38.h,
        CommonDropdownSize.l => 44.h,
      };

  double get _fontSize => switch (size) {
        CommonDropdownSize.s => 12.sp,
        CommonDropdownSize.m => 14.sp,
        CommonDropdownSize.l => 16.sp,
      };

  double get _iconSize => switch (size) {
        CommonDropdownSize.s => 12.sp,
        CommonDropdownSize.m => 14.sp,
        CommonDropdownSize.l => 18.sp,
      };

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.input.r),
      borderSide: BorderSide(color: color, width: width.w),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && onChanged != null;
    final textStyle = AppTypography.bodyM.copyWith(
      fontSize: _fontSize,
      height: 21 / 14,
      color: isEnabled ? AppColors.onSurface : AppColors.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: label,
                  style: AppTypography.bodyM.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 21 / 14,
                    color: AppColors.onSurface,
                  ),
                ),
                if (isRequired)
                  TextSpan(
                    text: ' *',
                    style: AppTypography.bodyM.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 21 / 14,
                      color: AppColors.error,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.xs.h),
        ],
        SizedBox(
          height: _fieldHeight,
          child: DropdownButtonFormField<T>(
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
                      color: AppColors.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
            style: textStyle,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: isEnabled
                  ? AppColors.onSurfaceVariant
                  : AppColors.outline,
              size: _iconSize,
            ),
            iconSize: _iconSize,
            dropdownColor: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.input.r),
            menuMaxHeight: 320.h,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 6.h,
              ),
              border: _border(AppColors.outline),
              enabledBorder: _border(AppColors.outline),
              disabledBorder: _border(
                AppColors.outline.withValues(alpha: 0.6),
              ),
              focusedBorder: _border(AppColors.highlightDark, width: 1.5),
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
    this.palette,
  });

  final List<CommonDropdownOption<T>> items;
  final String label;
  final T? value;
  final ValueChanged<T>? onSelected;
  final IconData? leadingIcon;
  final CommonDropdownSize size;
  final bool enabled;

  /// Pastel styling; `null` keeps the default look.
  final StampCardPalette? palette;

  double get _height => switch (size) {
        CommonDropdownSize.s => 32.h,
        CommonDropdownSize.m => 38.h,
        CommonDropdownSize.l => 44.h,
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
        CommonDropdownSize.s => 12.sp,
        CommonDropdownSize.m => 14.sp,
        CommonDropdownSize.l => 18.sp,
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
    final hue = palette;
    final radius = BorderRadius.circular(
      hue == null ? AppRadius.input.r : 14.r,
    );
    final fontSize = hue == null ? _fontSize : 14.sp;
    final labelText = Text(
      label,
      maxLines: hue == null ? null : 1,
      overflow: hue == null ? null : TextOverflow.ellipsis,
      style: AppTypography.bodyM.copyWith(
        fontSize: fontSize,
        color: hue?.accentDark,
        fontWeight: hue == null ? null : FontWeight.w600,
      ),
    );
    return PopupMenuButton<_PopupEntry<T>>(
      enabled: enabled && onSelected != null,
      onSelected: (entry) => onSelected?.call(entry.value),
      initialValue: _initialEntry,
      offset: Offset(0, _menuOffset),
      color: hue == null ? null : AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: radius),
      itemBuilder: (context) => [
        for (final item in items)
          PopupMenuItem<_PopupEntry<T>>(
            value: _PopupEntry<T>(item.value),
            child: Text(
              item.label,
              style: AppTypography.bodyM.copyWith(
                fontSize: fontSize,
                color: hue?.ink,
              ),
            ),
          ),
      ],
      child: Container(
        height: _height,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: hue?.slotBg ?? AppColors.surface,
          borderRadius: radius,
          border: Border.all(color: hue?.slotBorder ?? AppColors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                size: _iconSize,
                color: hue?.accentDark ?? AppColors.onSurface,
              ),
              SizedBox(width: AppSpacing.sm.w),
            ],
            if (hue == null)
              labelText
            else
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 110.w),
                child: labelText,
              ),
            SizedBox(width: AppSpacing.sm.w),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: _chevronSize,
              color: hue?.accentDark ?? AppColors.onSurfaceVariant,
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
