// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_config/app_config.dart' as _i651;
import 'package:app_sync/app_sync.dart' as _i453;
import 'package:common/common.dart' as _i107;
import 'package:firebase_storage/firebase_storage.dart' as _i457;
import 'package:injectable/injectable.dart' as _i526;
import 'package:sales/domain/usecases/print_receipt_usecase.dart' as _i478;
import 'package:settings/data/repositories/app_update_repository_impl.dart'
    as _i637;
import 'package:settings/domain/repositories/app_update_repository.dart'
    as _i835;
import 'package:settings/domain/usecases/check_app_update_usecase.dart'
    as _i503;
import 'package:settings/domain/usecases/install_app_update_usecase.dart'
    as _i181;
import 'package:settings/presentation/bloc/app_update/app_update_bloc.dart'
    as _i649;
import 'package:settings/presentation/bloc/payment_settings/payment_settings_bloc.dart'
    as _i154;
import 'package:settings/presentation/bloc/printer_settings/printer_settings_bloc.dart'
    as _i255;
import 'package:settings/presentation/bloc/receipt_settings/receipt_settings_bloc.dart'
    as _i288;
import 'package:settings/presentation/bloc/shelf_label_settings/shelf_label_settings_bloc.dart'
    as _i781;

class SettingsPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i781.ShelfLabelSettingsBloc>(() => _i781.ShelfLabelSettingsBloc(
          gh<_i107.GetShelfLabelSettingsUseCase>(),
          gh<_i107.GetStoreSettingsUseCase>(),
          gh<_i453.SyncService>(),
        ));
    gh.factory<_i255.PrinterSettingsBloc>(() => _i255.PrinterSettingsBloc(
          gh<_i107.PrinterSettingsRepository>(),
          gh<_i478.PrintReceiptUseCase>(),
        ));
    gh.lazySingleton<_i835.AppUpdateRepository>(
        () => _i637.AppUpdateRepositoryImpl(
              gh<_i651.AppConfig>(),
              gh<_i457.FirebaseStorage>(),
            ));
    gh.factory<_i288.ReceiptSettingsBloc>(() => _i288.ReceiptSettingsBloc(
          gh<_i107.GetActivePrintProfileUseCase>(),
          gh<_i107.GetStoreSettingsUseCase>(),
          gh<_i107.PrinterSettingsRepository>(),
          gh<_i453.SyncService>(),
        ));
    gh.factory<_i154.PaymentSettingsBloc>(() => _i154.PaymentSettingsBloc(
          gh<_i107.GetPromptPayIdUseCase>(),
          gh<_i107.SavePromptPayIdUseCase>(),
        ));
    gh.factory<_i503.CheckAppUpdateUseCase>(
        () => _i503.CheckAppUpdateUseCase(gh<_i835.AppUpdateRepository>()));
    gh.factory<_i181.InstallAppUpdateUseCase>(
        () => _i181.InstallAppUpdateUseCase(gh<_i835.AppUpdateRepository>()));
    gh.factory<_i649.AppUpdateBloc>(() => _i649.AppUpdateBloc(
          gh<_i503.CheckAppUpdateUseCase>(),
          gh<_i181.InstallAppUpdateUseCase>(),
        ));
  }
}
