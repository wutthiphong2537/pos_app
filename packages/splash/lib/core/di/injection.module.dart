// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_session/app_session.dart' as _i353;
import 'package:authentication/authentication.dart' as _i6;
import 'package:injectable/injectable.dart' as _i526;
import 'package:splash/presentation/bloc/splash/splash_bloc.dart' as _i472;

class SplashPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i472.SplashBloc>(() => _i472.SplashBloc(
          gh<_i353.GetStaffSessionUseCase>(),
          gh<_i6.AuthRepository>(),
        ));
  }
}
