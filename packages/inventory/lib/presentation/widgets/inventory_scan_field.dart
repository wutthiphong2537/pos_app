import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class InventoryScanField extends StatelessWidget {
  const InventoryScanField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hintText,
    this.onSubmitted,
    this.keyboardType,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final String hintText;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.captionM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: AppSpacing.sm.h),
        TextField(
          controller: controller,
          focusNode: focusNode,
          onSubmitted: onSubmitted,
          keyboardType: keyboardType,
          style: AppTypography.bodyM,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTypography.bodyM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
            filled: true,
            fillColor: AppColors.neutralLightLight,
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md.w,
              vertical: AppSpacing.md.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              borderSide: const BorderSide(color: AppColors.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              borderSide: const BorderSide(color: AppColors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              borderSide: BorderSide(color: AppColors.primary, width: 1.5.w),
            ),
          ),
        ),
      ],
    );
  }
}
