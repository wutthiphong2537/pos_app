import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'splash_routes.dart';

extension SplashNavigator on BuildContext {
  void goToSplash() {
    goNamed(SplashRouteNames.splash);
  }
}
