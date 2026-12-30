import 'package:go_router/go_router.dart';

import '../../presentation/pages/members_page.dart';
import 'customers_routes.dart';

class CustomersRouteConfig {
  const CustomersRouteConfig();

  List<RouteBase> get routes => [
    GoRoute(
      path: CustomersRoutes.members,
      name: CustomersRouteNames.members,
      builder: (context, state) => const MembersPage(),
    ),
  ];
}
