// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:common/core/di/injection.dart' as _i790;
import 'package:common/data/repositories/payment_settings_repository_impl.dart'
    as _i407;
import 'package:common/data/repositories/print_profile_repository_impl.dart'
    as _i786;
import 'package:common/data/repositories/printer_settings_repository_impl.dart'
    as _i1056;
import 'package:common/data/repositories/shelf_label_repository_impl.dart'
    as _i481;
import 'package:common/data/repositories/store_settings_repository_impl.dart'
    as _i160;
import 'package:common/domain/repositories/payment_settings_repository.dart'
    as _i988;
import 'package:common/domain/repositories/print_profile_repository.dart'
    as _i712;
import 'package:common/domain/repositories/printer_settings_repository.dart'
    as _i482;
import 'package:common/domain/repositories/shelf_label_repository.dart'
    as _i369;
import 'package:common/domain/repositories/store_settings_repository.dart'
    as _i196;
import 'package:common/domain/usecases/get_shelf_label_settings_usecase.dart'
    as _i35;
import 'package:common/domain/usecases/payment_settings_usecases.dart' as _i420;
import 'package:common/domain/usecases/print_profile_usecases.dart' as _i526;
import 'package:common/domain/usecases/store_settings_usecases.dart' as _i512;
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
    gh.lazySingleton<_i196.StoreSettingsRepository>(
        () => _i160.StoreSettingsRepositoryImpl(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i482.PrinterSettingsRepository>(() =>
        _i1056.PrinterSettingsRepositoryImpl(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i369.ShelfLabelRepository>(
        () => _i481.ShelfLabelRepositoryImpl(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i712.PrintProfileRepository>(
        () => _i786.PrintProfileRepositoryImpl(gh<_i460.SharedPreferences>()));
    gh.lazySingleton<_i988.PaymentSettingsRepository>(() =>
        _i407.PaymentSettingsRepositoryImpl(gh<_i460.SharedPreferences>()));
    gh.factory<_i526.ListPrintProfilesUseCase>(() =>
        _i526.ListPrintProfilesUseCase(gh<_i712.PrintProfileRepository>()));
    gh.factory<_i526.GetActivePrintProfileUseCase>(() =>
        _i526.GetActivePrintProfileUseCase(gh<_i712.PrintProfileRepository>()));
    gh.factory<_i526.GetActiveReceiptLayoutUseCase>(() =>
        _i526.GetActiveReceiptLayoutUseCase(
            gh<_i712.PrintProfileRepository>()));
    gh.factory<_i526.SavePrintProfileUseCase>(() =>
        _i526.SavePrintProfileUseCase(gh<_i712.PrintProfileRepository>()));
    gh.factory<_i526.SetActivePrintProfileUseCase>(() =>
        _i526.SetActivePrintProfileUseCase(gh<_i712.PrintProfileRepository>()));
    gh.factory<_i526.DeletePrintProfileUseCase>(() =>
        _i526.DeletePrintProfileUseCase(gh<_i712.PrintProfileRepository>()));
    gh.factory<_i526.CreatePrintProfileUseCase>(() =>
        _i526.CreatePrintProfileUseCase(gh<_i712.PrintProfileRepository>()));
    gh.factory<_i512.GetStoreSettingsUseCase>(() =>
        _i512.GetStoreSettingsUseCase(gh<_i196.StoreSettingsRepository>()));
    gh.factory<_i512.SaveStoreSettingsUseCase>(() =>
        _i512.SaveStoreSettingsUseCase(gh<_i196.StoreSettingsRepository>()));
    gh.factory<_i35.GetShelfLabelSettingsUseCase>(() =>
        _i35.GetShelfLabelSettingsUseCase(gh<_i369.ShelfLabelRepository>()));
    gh.factory<_i420.GetPromptPayIdUseCase>(() =>
        _i420.GetPromptPayIdUseCase(gh<_i988.PaymentSettingsRepository>()));
    gh.factory<_i420.SavePromptPayIdUseCase>(() =>
        _i420.SavePromptPayIdUseCase(gh<_i988.PaymentSettingsRepository>()));
  }
}

class _$CommonRegisterModule extends _i790.CommonRegisterModule {}
