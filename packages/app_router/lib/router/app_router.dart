import 'package:app_shell/app_shell.dart';
import 'package:authentication/authentication.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:splash/splash.dart';

import '../core/constants/app_routes.dart';
import 'auth_redirect.dart';

class AppRouter {
  AppRouter(
    this._getIt, {
    required this._refreshListenable,
  });

  final GetIt _getIt;
  final Listenable _refreshListenable;

  GoRouter get router => GoRouter(
        initialLocation: AppRoutes.initial,
        debugLogDiagnostics: kDebugMode,
        refreshListenable: _refreshListenable,
        redirect: (context, state) => resolveAuthRedirect(_getIt, state),
        routes: [
          ...SplashRouteConfig(
            () => _getIt<SplashBloc>(),
          ).routes,
          ...AuthenticationRouteConfig(
            () => _getIt<LoginBloc>(),
            () => _getIt<LoginFormBloc>(),
          ).routes,
          ...const AppShellRouteConfig().routes,
        ],
      );
}
