// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_database/app_database.dart' as _i524;
import 'package:app_event_bus/app_event_bus.dart' as _i547;
import 'package:app_session/app_session.dart' as _i353;
import 'package:authentication/data/repositories/auth_repository_impl.dart'
    as _i481;
import 'package:authentication/domain/repositories/auth_repository.dart'
    as _i664;
import 'package:authentication/domain/usecases/login_usecase.dart' as _i810;
import 'package:authentication/presentation/bloc/login/form/login_form_bloc.dart'
    as _i110;
import 'package:authentication/presentation/bloc/login/save/login_bloc.dart'
    as _i809;
import 'package:injectable/injectable.dart' as _i526;

class AuthenticationPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i110.LoginFormBloc>(() => _i110.LoginFormBloc());
    gh.lazySingleton<_i664.AuthRepository>(() => _i481.AuthRepositoryImpl(
          gh<_i524.StaffDao>(),
          gh<_i353.StaffSessionRepository>(),
          gh<_i547.AppEventBus>(),
        ));
    gh.factory<_i810.LoginUseCase>(
        () => _i810.LoginUseCase(gh<_i664.AuthRepository>()));
    gh.factory<_i809.LoginBloc>(
        () => _i809.LoginBloc(gh<_i810.LoginUseCase>()));
  }
}
