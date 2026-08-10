import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'authentication_routes.dart';

extension AuthenticationNavigator on BuildContext {
  void goToLogin() => go(AuthenticationRoutes.login);
}
