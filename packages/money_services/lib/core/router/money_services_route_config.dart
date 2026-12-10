import 'package:go_router/go_router.dart';

import '../../presentation/pages/money_services_page.dart';
import 'money_services_routes.dart';

class MoneyServicesRouteConfig {
  const MoneyServicesRouteConfig();

  List<RouteBase> get routes => [
        GoRoute(
          path: MoneyServicesRoutes.moneyServices,
          name: MoneyServicesRouteNames.moneyServices,
          builder: (context, state) => const MoneyServicesPage(),
        ),
      ];
}