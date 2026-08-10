import 'package:go_router/go_router.dart';

import '../../presentation/bloc/login/form/login_form_bloc.dart';
import '../../presentation/bloc/login/save/login_bloc.dart';
import '../../presentation/pages/login_page.dart';
import 'authentication_routes.dart';

class AuthenticationRouteConfig {
  const AuthenticationRouteConfig(
    this._loginBlocFactory,
    this._loginFormBlocFactory,
  );

  final LoginBloc Function() _loginBlocFactory;
  final LoginFormBloc Function() _loginFormBlocFactory;

  List<RouteBase> get routes => [
        GoRoute(
          path: AuthenticationRoutes.login,
          name: AuthenticationRouteNames.login,
          builder: (context, state) => LoginPage(
            loginBlocFactory: _loginBlocFactory,
            loginFormBlocFactory: _loginFormBlocFactory,
          ),
        ),
      ];
}
