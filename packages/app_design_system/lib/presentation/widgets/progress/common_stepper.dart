import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

enum CommonStepState { done, current, notDone }

class CommonStepper extends StatelessWidget {
  const CommonStepper({
    super.key,
    required this.labels,
    required this.currentIndex,
    this.onStepTapped,
  });

  final List<String> labels;
  final int currentIndex;
  final ValueChanged<int>? onStepTapped;

  @override
  Widget build(BuildContext context) {
    assert(labels.length >= 2, 'Stepper requires at least 2 steps');
    assert(
      currentIndex >= 0 && currentIndex < labels.length,
      'currentIndex must be within labels range',
    );

    return SizedBox(
      height: 83.h,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: _StepItem(
                index: i,
                label: labels[i],
                state: _stateFor(i),
                isFirst: i == 0,
                isLast: i == labels.length - 1,
                connectorBeforeActive: i > 0 && i <= currentIndex,
                connectorAfterActive: i < currentIndex,
                onTap: onStepTapped == null ? null : () => onStepTapped!(i),
              ),
            ),
        ],
      ),
    );
  }

  CommonStepState _stateFor(int index) {
    if (index < currentIndex) {
      return CommonStepState.done;
    }
    if (index == currentIndex) {
      return CommonStepState.current;
    }
    return CommonStepState.notDone;
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.index,
    required this.label,
    required this.state,
    required this.isFirst,
    required this.isLast,
    required this.connectorBeforeActive,
    required this.connectorAfterActive,
    this.onTap,
  });

  final int index;
  final String label;
  final CommonStepState state;
  final bool isFirst;
  final bool isLast;
  final bool connectorBeforeActive;
  final bool connectorAfterActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 32.h,
          child: Row(
            children: [
              Expanded(
                child: isFirst
                    ? const SizedBox.shrink()
                    : _ConnectorLine(isActive: connectorBeforeActive),
              ),
              _StepIndicator(
                index: index,
                state: state,
              ),
              Expanded(
                child: isLast
                    ? const SizedBox.shrink()
                    : _ConnectorLine(isActive: connectorAfterActive),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.sm.h),
        Text(
          label,
          style: _labelStyle,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );

    if (onTap == null) {
      return content;
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: content,
    );
  }

  TextStyle get _labelStyle => switch (state) {
        CommonStepState.done => AppTypography.captionM.copyWith(
            color: AppColors.primary,
            letterSpacing: 0.5.sp,
          ),
        CommonStepState.current => AppTypography.bodyS.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        CommonStepState.notDone => AppTypography.bodyS.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
      };
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.index,
    required this.state,
  });

  final int index;
  final CommonStepState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32.w,
      height: 32.w,
      decoration: BoxDecoration(
        color: switch (state) {
          CommonStepState.done || CommonStepState.current => AppColors.primary,
          CommonStepState.notDone => AppColors.neutralLightMedium,
        },
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: switch (state) {
        CommonStepState.done => Icon(
            Icons.check,
            size: 16.sp,
            color: AppColors.onPrimary,
          ),
        CommonStepState.current || CommonStepState.notDone => Text(
            '${index + 1}',
            style: AppTypography.captionM.copyWith(
              color: state == CommonStepState.current
                  ? AppColors.onPrimary
                  : AppColors.onSurfaceVariant,
              letterSpacing: 0,
            ),
          ),
      },
    );
  }
}

class _ConnectorLine extends StatelessWidget {
  const _ConnectorLine({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        height: 2.h,
        color: isActive ? AppColors.primary : AppColors.neutralLightMedium,
      ),
    );
  }
}
