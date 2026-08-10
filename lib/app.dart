import 'package:app_design_system/app_design_system.dart';
import 'package:app_di/app_di.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'flavors.dart' show F;

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return DesignSystemMaterialApp(
      designSize: DesignSize.tablet,
      builder: (context, child) => MaterialApp.router(
        supportedLocales: const [Locale('th'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        title: F.title,
        theme: DesignSystemTheme.light(),
        routerConfig: getIt<GoRouter>(),
        builder: (context, child) => _flavorBanner(
          show: kDebugMode,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      child: const SizedBox.shrink(),
    );
  }

  Widget _flavorBanner({
    required Widget child,
    bool show = true,
  }) =>
      show
          ? Banner(
              location: BannerLocation.topStart,
              message: F.name,
              color: Colors.green.withValues(alpha: 0.6),
              textStyle: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12.sp,
                letterSpacing: 1.0,
              ),
              textDirection: TextDirection.ltr,
              child: child,
            )
          : child;
}
