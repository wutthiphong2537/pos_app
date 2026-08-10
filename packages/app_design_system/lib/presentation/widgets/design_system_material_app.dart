import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/design_size.dart';

class DesignSystemMaterialApp extends StatelessWidget {
  const DesignSystemMaterialApp({
    super.key,
    required this.child,
    this.designSize = DesignSize.tablet,
    this.minTextAdapt = true,
    this.splitScreenMode = true,
    this.builder,
  });

  final Size designSize;
  final bool minTextAdapt;
  final bool splitScreenMode;
  final Widget Function(BuildContext, Widget?)? builder;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: designSize,
      minTextAdapt: minTextAdapt,
      splitScreenMode: splitScreenMode,
      builder: builder,
      child: child,
    );
  }
}
