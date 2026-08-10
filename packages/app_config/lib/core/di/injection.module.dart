// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_config/dev_config.dart' as _i485;
import 'package:app_config/domain/entities/app_config.dart' as _i290;
import 'package:app_config/prd_config.dart' as _i572;
import 'package:app_config/stg_config.dart' as _i408;
import 'package:injectable/injectable.dart' as _i526;

const String _dev = 'dev';
const String _stg = 'stg';
const String _prod = 'prod';

class AppConfigPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i290.AppConfig>(
      () => _i485.DevConfig(),
      registerFor: {_dev},
    );
    gh.singleton<_i290.AppConfig>(
      () => _i408.StgConfig(),
      registerFor: {_stg},
    );
    gh.singleton<_i290.AppConfig>(
      () => _i572.PrdConfig(),
      registerFor: {_prod},
    );
  }
}
