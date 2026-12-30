import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'customers_routes.dart';

extension CustomersNavigator on BuildContext {
  void goToMembers() => goNamed(CustomersRouteNames.members);
}
