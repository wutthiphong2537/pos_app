// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_event_bus/app_event_bus.dart' as _i547;
import 'package:app_session/data/repositories/staff_session_repository_impl.dart'
    as _i210;
import 'package:app_session/domain/repositories/staff_session_repository.dart'
    as _i629;
import 'package:app_session/domain/usecases/clear_session_usecase.dart'
    as _i526;
import 'package:app_session/domain/usecases/get_staff_session_usecase.dart'
    as _i480;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

class AppSessionPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i629.StaffSessionRepository>(
        () => _i210.StaffSessionRepositoryImpl(gh<_i460.SharedPreferences>()));
    gh.factory<_i526.ClearSessionUseCase>(() => _i526.ClearSessionUseCase(
          gh<_i547.AppEventBus>(),
          gh<_i629.StaffSessionRepository>(),
        ));
    gh.factory<_i480.GetStaffSessionUseCase>(
        () => _i480.GetStaffSessionUseCase(gh<_i629.StaffSessionRepository>()));
  }
}
