import 'package:app_session/app_session.dart';
import 'package:authentication/authentication.dart';
import 'package:app_shell/app_shell.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:splash/splash.dart';

Future<String?> resolveAuthRedirect(
  GetIt getIt,
  GoRouterState state,
) async {
  final session = await getIt<GetStaffSessionUseCase>().call();
  final location = state.matchedLocation;
  final isLogin = location == AuthenticationRoutes.login;
  final isSplash = location == SplashRoutes.splash;

  if (session == null && !isLogin && !isSplash) {
    return AuthenticationRoutes.login;
  }
  if (session != null && isLogin) {
    return AppShellRoutes.sales;
  }
  return null;
}
