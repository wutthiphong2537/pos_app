import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class AuthFrame extends StatelessWidget {
  const AuthFrame({
    required this.subtitle,
    required this.child,
    this.title = 'POS Mini Mart',
    this.fitChild = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;

  /// When true, [child] receives the leftover height so it can shrink.
  final bool fitChild;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420.w),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl.w,
                AppSpacing.md.h,
                AppSpacing.xl.w,
                AppSpacing.sm.h,
              ),
              child: Column(
                children: [
                  Text(title, style: AppTypography.displayTitle),
                  SizedBox(height: AppSpacing.xs.h),
                  Text(
                    subtitle,
                    style: AppTypography.bodyM.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  Expanded(
                    child: fitChild ? child : _CenteredScroll(child: child),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CenteredScroll extends StatelessWidget {
  const _CenteredScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}
