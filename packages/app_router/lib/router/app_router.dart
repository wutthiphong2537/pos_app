import 'package:app_shell/app_shell.dart';
import 'package:authentication/authentication.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:splash/splash.dart';

import '../core/constants/app_routes.dart';
import 'auth_redirect.dart';

class AppRouter {
  final GetIt _getIt;
  final Listenable _refreshListenable;

  AppRouter(this._getIt, {required Listenable refreshListenable})
    : _refreshListenable = refreshListenable;

  GoRouter get router => GoRouter(
    initialLocation: AppRoutes.initial,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: _refreshListenable,
    redirect: (context, state) => resolveAuthRedirect(_getIt, state),
    routes: [
      ...SplashRouteConfig(() => _getIt<SplashBloc>()).routes,
      ...AuthenticationRouteConfig(
        loginBlocFactory: () => _getIt<LoginBloc>(),
        loginFormBlocFactory: () => _getIt<LoginFormBloc>(),
        setupPinBlocFactory: () => _getIt<SetupPinBloc>(),
        setupPinFormBlocFactory: () => _getIt<SetupPinFormBloc>(),
        unlockBlocFactory: () => _getIt<UnlockBloc>(),
        unlockFormBlocFactory: () => _getIt<UnlockFormBloc>(),
      ).routes,
      ...const AppShellRouteConfig().routes,
    ],
  );
}
