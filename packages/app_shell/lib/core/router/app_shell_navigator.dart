import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_shell_routes.dart';

extension AppShellNavigator on BuildContext {
  void goToSales() {
    goNamed(AppShellRouteNames.sales);
  }

  void goToProducts() {
    goNamed(AppShellRouteNames.products);
  }

  void goToInventory() {
    goNamed(AppShellRouteNames.inventory);
  }

  void goToReports() {
    goNamed(AppShellRouteNames.reports);
  }

  void goToSettings() {
    goNamed(AppShellRouteNames.settings);
  }

  void goToSync() {
    unawaited(pushNamed(AppShellRouteNames.sync));
  }
}
