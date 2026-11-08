import 'package:app_shell/app_shell.dart';
import 'package:authentication/authentication.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:splash/splash.dart';

Future<String?> resolveAuthRedirect(GetIt getIt, GoRouterState state) async {
  final location = state.matchedLocation;
  if (location == SplashRoutes.splash) {
    return null;
  }

  final gate = await getIt<GetAuthGateUseCase>().call();
  final target = switch (gate) {
    AuthGate.signedOut => AuthenticationRoutes.login,
    AuthGate.needsPinSetup => AuthenticationRoutes.setupPin,
    AuthGate.locked => AuthenticationRoutes.unlock,
    AuthGate.unlocked => null,
  };

  if (target == null) {
    final isAuthRoute =
        location == AuthenticationRoutes.login ||
        location == AuthenticationRoutes.setupPin ||
        location == AuthenticationRoutes.unlock;
    if (isAuthRoute) {
      return AppShellRoutes.sales;
    }
    return null;
  }
  if (location == target) {
    return null;
  }
  return target;
}
