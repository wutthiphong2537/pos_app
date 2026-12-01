// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_event_bus/app_event_bus.dart' as _i547;
import 'package:app_session/app_session.dart' as _i353;
import 'package:app_sync/app_sync.dart' as _i453;
import 'package:authentication/data/repositories/auth_repository_impl.dart'
    as _i481;
import 'package:authentication/data/repositories/device_pin_store_impl.dart'
    as _i871;
import 'package:authentication/data/repositories/remembered_login_store_impl.dart'
    as _i803;
import 'package:authentication/domain/repositories/auth_repository.dart'
    as _i664;
import 'package:authentication/domain/repositories/device_pin_store.dart'
    as _i778;
import 'package:authentication/domain/repositories/remembered_login_store.dart'
    as _i597;
import 'package:authentication/domain/usecases/get_auth_gate_usecase.dart'
    as _i592;
import 'package:authentication/domain/usecases/set_device_pin_usecase.dart'
    as _i894;
import 'package:authentication/domain/usecases/sign_in_with_email_usecase.dart'
    as _i638;
import 'package:authentication/domain/usecases/sign_out_usecase.dart' as _i559;
import 'package:authentication/domain/usecases/unlock_with_pin_usecase.dart'
    as _i112;
import 'package:authentication/presentation/bloc/login/form/login_form_bloc.dart'
    as _i110;
import 'package:authentication/presentation/bloc/login/save/login_bloc.dart'
    as _i809;
import 'package:authentication/presentation/bloc/setup_pin/form/setup_pin_form_bloc.dart'
    as _i83;
import 'package:authentication/presentation/bloc/setup_pin/save/setup_pin_bloc.dart'
    as _i573;
import 'package:authentication/presentation/bloc/unlock/form/unlock_form_bloc.dart'
    as _i84;
import 'package:authentication/presentation/bloc/unlock/save/unlock_bloc.dart'
    as _i630;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

class AuthenticationPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i83.SetupPinFormBloc>(() => _i83.SetupPinFormBloc());
    gh.factory<_i84.UnlockFormBloc>(() => _i84.UnlockFormBloc());
    gh.lazySingleton<_i778.DevicePinStore>(
        () => _i871.DevicePinStoreImpl(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i597.RememberedLoginStore>(
        () => _i803.RememberedLoginStoreImpl(gh<_i460.SharedPreferences>()));
    gh.factory<_i110.LoginFormBloc>(
        () => _i110.LoginFormBloc(gh<_i597.RememberedLoginStore>()));
    gh.lazySingleton<_i664.AuthRepository>(() => _i481.AuthRepositoryImpl(
          gh<_i453.CloudAccountService>(),
          gh<_i778.DevicePinStore>(),
          gh<_i353.StaffSessionRepository>(),
          gh<_i547.AppEventBus>(),
        ));
    gh.factory<_i592.GetAuthGateUseCase>(
        () => _i592.GetAuthGateUseCase(gh<_i664.AuthRepository>()));
    gh.factory<_i894.SetDevicePinUseCase>(
        () => _i894.SetDevicePinUseCase(gh<_i664.AuthRepository>()));
    gh.factory<_i638.SignInWithEmailUseCase>(
        () => _i638.SignInWithEmailUseCase(gh<_i664.AuthRepository>()));
    gh.factory<_i559.SignOutUseCase>(
        () => _i559.SignOutUseCase(gh<_i664.AuthRepository>()));
    gh.factory<_i112.UnlockWithPinUseCase>(
        () => _i112.UnlockWithPinUseCase(gh<_i664.AuthRepository>()));
    gh.factory<_i573.SetupPinBloc>(() => _i573.SetupPinBloc(
          gh<_i894.SetDevicePinUseCase>(),
          gh<_i559.SignOutUseCase>(),
        ));
    gh.factory<_i630.UnlockBloc>(() => _i630.UnlockBloc(
          gh<_i112.UnlockWithPinUseCase>(),
          gh<_i559.SignOutUseCase>(),
        ));
    gh.factory<_i809.LoginBloc>(
        () => _i809.LoginBloc(gh<_i638.SignInWithEmailUseCase>()));
  }
}
