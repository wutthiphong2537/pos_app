// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:common/core/di/injection.dart' as _i790;
import 'package:common/data/repositories/printer_settings_repository_impl.dart'
    as _i1056;
import 'package:common/domain/repositories/printer_settings_repository.dart'
    as _i482;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

class CommonPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) async {
    final commonRegisterModule = _$CommonRegisterModule();
    gh.factory<_i558.FlutterSecureStorage>(
        () => commonRegisterModule.secureStorage);
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => commonRegisterModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i482.PrinterSettingsRepository>(() =>
        _i1056.PrinterSettingsRepositoryImpl(gh<_i460.SharedPreferences>()));
  }
}

class _$CommonRegisterModule extends _i790.CommonRegisterModule {}
