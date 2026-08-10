import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

enum CommonProgressBarVariant { linear, stepped }

class CommonProgressBar extends StatelessWidget {
  const CommonProgressBar({
    super.key,
    required this.value,
    this.variant = CommonProgressBarVariant.linear,
    this.totalSteps,
    this.currentStep,
    this.height,
    this.width,
    this.backgroundColor,
    this.progressColor,
  })  : assert(
          variant != CommonProgressBarVariant.stepped ||
              (totalSteps != null &&
                  currentStep != null &&
                  totalSteps > 0 &&
                  currentStep >= 0 &&
                  currentStep <= totalSteps),
          'Stepped variant requires totalSteps and currentStep',
        ),
        assert(value >= 0 && value <= 1, 'value must be between 0 and 1');

  const CommonProgressBar.stepped({
    super.key,
    required this.totalSteps,
    required this.currentStep,
    this.height,
    this.width,
    this.backgroundColor,
    this.progressColor,
  })  : variant = CommonProgressBarVariant.stepped,
        value = 0;

  final double value;
  final CommonProgressBarVariant variant;
  final int? totalSteps;
  final int? currentStep;
  final double? height;
  final double? width;
  final Color? backgroundColor;
  final Color? progressColor;

  @override
  Widget build(BuildContext context) {
    final barHeight = height ?? 8.h;
    final trackColor = backgroundColor ?? AppColors.neutralLightMedium;
    final fillColor = progressColor ?? AppColors.primary;

    return SizedBox(
      width: width ?? 300.w,
      height: barHeight,
      child: variant == CommonProgressBarVariant.stepped
          ? _SteppedTrack(
              totalSteps: totalSteps!,
              currentStep: currentStep!,
              trackColor: trackColor,
              fillColor: fillColor,
              barHeight: barHeight,
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(barHeight / 2),
              child: LinearProgressIndicator(
                value: value,
                minHeight: barHeight,
                backgroundColor: trackColor,
                color: fillColor,
              ),
            ),
    );
  }
}

class _SteppedTrack extends StatelessWidget {
  const _SteppedTrack({
    required this.totalSteps,
    required this.currentStep,
    required this.trackColor,
    required this.fillColor,
    required this.barHeight,
  });

  final int totalSteps;
  final int currentStep;
  final Color trackColor;
  final Color fillColor;
  final double barHeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < totalSteps; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.xs.w),
          Expanded(
            child: Container(
              height: barHeight,
              decoration: BoxDecoration(
                color: i < currentStep ? fillColor : trackColor,
                borderRadius: BorderRadius.circular(barHeight / 2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
