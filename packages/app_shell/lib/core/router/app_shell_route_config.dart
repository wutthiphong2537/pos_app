import 'package:go_router/go_router.dart';
import 'package:inventory/inventory.dart';
import 'package:products/products.dart';
import 'package:reports/reports.dart';
import 'package:sales/sales.dart';
import 'package:settings/settings.dart';

import '../../presentation/pages/shell_page.dart';
import '../../presentation/pages/sync_page.dart';
import 'app_shell_routes.dart';

class AppShellRouteConfig {
  const AppShellRouteConfig();

  List<RouteBase> get routes => [
        GoRoute(
          path: AppShellRoutes.sync,
          name: AppShellRouteNames.sync,
          builder: (context, state) => const SyncPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return ShellPage(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppShellRoutes.sales,
                  name: AppShellRouteNames.sales,
                  builder: (context, state) => const SalesPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: const ProductsRouteConfig().routes,
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppShellRoutes.inventory,
                  name: AppShellRouteNames.inventory,
                  builder: (context, state) => const InventoryPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppShellRoutes.reports,
                  name: AppShellRouteNames.reports,
                  builder: (context, state) => const ReportsPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppShellRoutes.settings,
                  name: AppShellRouteNames.settings,
                  builder: (context, state) => const SettingsPage(),
                ),
              ],
            ),
          ],
        ),
      ];
}
