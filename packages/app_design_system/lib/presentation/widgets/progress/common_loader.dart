import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';

class CommonLoader extends StatelessWidget {
  const CommonLoader({
    super.key,
    this.size,
    this.progress,
    this.color,
    this.strokeWidth,
  });

  final double? size;
  final double? progress;
  final Color? color;
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    final dimension = size ?? 32.w;
    final indicatorColor = color ?? AppColors.primary;
    final lineWidth = strokeWidth ?? 3.w;

    if (progress == null) {
      return SizedBox(
        width: dimension,
        height: dimension,
        child: CircularProgressIndicator(
          strokeWidth: lineWidth,
          color: indicatorColor,
        ),
      );
    }

    return SizedBox(
      width: dimension,
      height: dimension,
      child: CircularProgressIndicator(
        value: progress!.clamp(0, 1),
        strokeWidth: lineWidth,
        color: indicatorColor,
        backgroundColor: AppColors.neutralLightMedium,
      ),
    );
  }
}
