import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// DreamsPOS form input — Figma `Input with placeholder` (node 149:132272).
class CommonTextField extends StatelessWidget {
  const CommonTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.showCursor,
    this.isRequired = false,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.suffixIcon,
    this.maxLines = 1,
    this.minLines,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool? showCursor;
  final bool isRequired;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final Widget? suffixIcon;
  final int maxLines;
  final int? minLines;

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.input.r),
      borderSide: BorderSide(color: color, width: width.w),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMultiline = maxLines > 1 || (minLines ?? 1) > 1;
    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onTap: onTap,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      showCursor: showCursor,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      maxLines: obscureText ? 1 : maxLines,
      minLines: obscureText ? 1 : minLines,
      style: AppTypography.bodyM.copyWith(
        color: AppColors.onSurface,
        height: 21 / 14,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        suffixIcon: suffixIcon,
        isDense: true,
        hintStyle: AppTypography.bodyM.copyWith(
          color: AppColors.onSurfaceVariant,
          height: 21 / 14,
        ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12.w,
          vertical: isMultiline ? (10 * 2).h : (6 * 2).h,
        ),
        border: _border(AppColors.outline),
        enabledBorder: _border(AppColors.outline),
        disabledBorder: _border(AppColors.outline.withValues(alpha: 0.6)),
        focusedBorder: _border(AppColors.highlightMedium, width: 1.5),
      ),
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
        if (isMultiline) field else SizedBox(height: 48.h, child: field),
      ],
    );
  }
}
