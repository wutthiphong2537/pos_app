import 'package:app_shell/app_shell.dart';
import 'package:authentication/authentication.dart';
import 'package:flutter/material.dart';

import '../bloc/splash/splash_state.dart';

void handleSplashNavigation(BuildContext context, SplashNavigate state) {
  switch (state.destination) {
    case SplashDestination.login:
      context.goToLogin();
    case SplashDestination.setupPin:
      context.goToSetupPin();
    case SplashDestination.unlock:
      context.goToUnlock();
    case SplashDestination.sales:
      context.goToSales();
  }
}
