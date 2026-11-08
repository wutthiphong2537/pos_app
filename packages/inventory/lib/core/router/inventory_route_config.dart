import 'package:go_router/go_router.dart';

import '../../location_count/presentation/pages/location_count_page.dart';
import '../../location_count/presentation/pages/location_count_pick_page.dart';
import '../../location_products/presentation/pages/location_products_page.dart';
import '../../presentation/pages/inventory_hub_page.dart';
import '../../presentation/pages/inventory_page.dart';
import '../../presentation/pages/stock_alerts_page.dart';
import '../../presentation/pages/storage_locations_page.dart';
import 'inventory_routes.dart';

class InventoryRouteConfig {
  const InventoryRouteConfig();

  List<RouteBase> get routes => [
        GoRoute(
          path: InventoryRoutes.list,
          name: InventoryRouteNames.hub,
          builder: (context, state) => const InventoryHubPage(),
          routes: [
            GoRoute(
              path: 'products',
              name: InventoryRouteNames.products,
              builder: (context, state) => const InventoryPage(),
            ),
            GoRoute(
              path: 'locations',
              name: InventoryRouteNames.storageLocations,
              builder: (context, state) => const StorageLocationsPage(),
              routes: [
                GoRoute(
                  path: ':${InventoryRouteParams.locationId}/products',
                  name: InventoryRouteNames.locationProducts,
                  builder: (context, state) {
                    final locationId =
                        state.pathParameters[InventoryRouteParams.locationId]!;
                    return LocationProductsPage(locationId: locationId);
                  },
                ),
              ],
            ),
            GoRoute(
              path: 'alerts',
              name: InventoryRouteNames.stockAlerts,
              builder: (context, state) => const StockAlertsPage(),
            ),
            GoRoute(
              path: 'count',
              name: InventoryRouteNames.locationCount,
              builder: (context, state) => const LocationCountPickPage(),
              routes: [
                GoRoute(
                  path: ':${InventoryRouteParams.locationId}',
                  name: InventoryRouteNames.locationCountSession,
                  builder: (context, state) {
                    final locationId =
                        state.pathParameters[InventoryRouteParams.locationId]!;
                    return LocationCountPage(locationId: locationId);
                  },
                ),
              ],
            ),
          ],
        ),
      ];
}
