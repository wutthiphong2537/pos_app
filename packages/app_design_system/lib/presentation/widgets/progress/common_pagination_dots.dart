import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class CommonPaginationDots extends StatelessWidget {
  const CommonPaginationDots({
    super.key,
    required this.count,
    required this.activeIndex,
    this.onDotTapped,
    this.activeColor,
    this.inactiveColor,
    this.dotSize,
    this.spacing,
  });

  final int count;
  final int activeIndex;
  final ValueChanged<int>? onDotTapped;
  final Color? activeColor;
  final Color? inactiveColor;
  final double? dotSize;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    assert(count > 0, 'count must be greater than 0');
    assert(
      activeIndex >= 0 && activeIndex < count,
      'activeIndex must be within count range',
    );

    final size = dotSize ?? 8.w;
    final gap = spacing ?? AppSpacing.sm.w;
    final active = activeColor ?? AppColors.primary;
    final inactive = inactiveColor ?? AppColors.neutralLightMedium;

    return SizedBox(
      height: size,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) SizedBox(width: gap),
            _Dot(
              size: size,
              isActive: i == activeIndex,
              activeColor: active,
              inactiveColor: inactive,
              onTap: onDotTapped == null ? null : () => onDotTapped!(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.size,
    required this.isActive,
    required this.activeColor,
    required this.inactiveColor,
    this.onTap,
  });

  final double size;
  final bool isActive;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dot = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isActive ? activeColor : inactiveColor,
        shape: BoxShape.circle,
      ),
    );

    if (onTap == null) {
      return dot;
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: dot,
    );
  }
}
