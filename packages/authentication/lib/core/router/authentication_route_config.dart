import 'package:go_router/go_router.dart';

import '../../presentation/bloc/login/form/login_form_bloc.dart';
import '../../presentation/bloc/login/save/login_bloc.dart';
import '../../presentation/bloc/setup_pin/form/setup_pin_form_bloc.dart';
import '../../presentation/bloc/setup_pin/save/setup_pin_bloc.dart';
import '../../presentation/bloc/unlock/form/unlock_form_bloc.dart';
import '../../presentation/bloc/unlock/save/unlock_bloc.dart';
import '../../presentation/pages/login_page.dart';
import '../../presentation/pages/setup_pin_page.dart';
import '../../presentation/pages/unlock_page.dart';
import 'authentication_routes.dart';

class AuthenticationRouteConfig {
  const AuthenticationRouteConfig({
    required this.loginBlocFactory,
    required this.loginFormBlocFactory,
    required this.setupPinBlocFactory,
    required this.setupPinFormBlocFactory,
    required this.unlockBlocFactory,
    required this.unlockFormBlocFactory,
  });

  final LoginBloc Function() loginBlocFactory;
  final LoginFormBloc Function() loginFormBlocFactory;
  final SetupPinBloc Function() setupPinBlocFactory;
  final SetupPinFormBloc Function() setupPinFormBlocFactory;
  final UnlockBloc Function() unlockBlocFactory;
  final UnlockFormBloc Function() unlockFormBlocFactory;

  List<RouteBase> get routes => [
    GoRoute(
      path: AuthenticationRoutes.login,
      name: AuthenticationRouteNames.login,
      builder: (context, state) => LoginPage(
        loginBlocFactory: loginBlocFactory,
        loginFormBlocFactory: loginFormBlocFactory,
      ),
    ),
    GoRoute(
      path: AuthenticationRoutes.setupPin,
      name: AuthenticationRouteNames.setupPin,
      builder: (context, state) => SetupPinPage(
        setupPinBlocFactory: setupPinBlocFactory,
        setupPinFormBlocFactory: setupPinFormBlocFactory,
      ),
    ),
    GoRoute(
      path: AuthenticationRoutes.unlock,
      name: AuthenticationRouteNames.unlock,
      builder: (context, state) => UnlockPage(
        unlockBlocFactory: unlockBlocFactory,
        unlockFormBlocFactory: unlockFormBlocFactory,
      ),
    ),
  ];
}
