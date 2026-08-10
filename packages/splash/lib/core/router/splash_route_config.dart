import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/bloc/splash/splash_bloc.dart';
import '../../presentation/pages/splash_page.dart';
import 'splash_routes.dart';

typedef SplashBlocFactory = SplashBloc Function();

class SplashRouteConfig {
  const SplashRouteConfig(this._createSplashBloc);

  final SplashBlocFactory _createSplashBloc;

  List<RouteBase> get routes => [
        GoRoute(
          path: SplashRoutes.splash,
          name: SplashRouteNames.splash,
          builder: (context, state) {
            return BlocProvider(
              create: (_) => _createSplashBloc(),
              child: const SplashPage(),
            );
          },
        ),
      ];
}
