import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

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
        child: Column(
          children: [
            Expanded(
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
                          child: fitChild
                              ? LayoutBuilder(
                                  builder: (context, constraints) {
                                    return Align(
                                      alignment: Alignment.center,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: constraints.maxWidth,
                                          maxHeight: constraints.maxHeight,
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: child,
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : _CenteredScroll(child: child),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const _AppVersionLabel(),
          ],
        ),
      ),
    );
  }
}

class _AppVersionLabel extends StatefulWidget {
  const _AppVersionLabel();

  @override
  State<_AppVersionLabel> createState() => _AppVersionLabelState();
}

class _AppVersionLabelState extends State<_AppVersionLabel> {
  String _label = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) {
        return;
      }
      setState(() {
        _label = 'v${info.version} (${info.buildNumber})';
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _label = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_label.isEmpty) {
      return SizedBox(height: AppSpacing.lg.h);
    }
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xl.w,
        right: AppSpacing.xl.w,
        bottom: AppSpacing.md.h,
        top: AppSpacing.xs.h,
      ),
      child: Text(
        _label,
        style: AppTypography.captionM.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
        textAlign: TextAlign.center,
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
