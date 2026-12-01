import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class PinDots extends StatelessWidget {
  const PinDots({required this.filled, required this.length, super.key});

  /// Masked or raw digits — only [String.length] is used for fill count.
  final String filled;
  final int length;

  @override
  Widget build(BuildContext context) {
    final filledCount = filled.length.clamp(0, length);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (index) {
        final isFilled = index < filledCount;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 18.w,
            height: 18.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isFilled ? AppColors.primary : AppColors.surface,
              border: Border.all(
                color: isFilled ? AppColors.primary : AppColors.outline,
                width: 2,
              ),
            ),
          ),
        );
      }),
    );
  }
}
