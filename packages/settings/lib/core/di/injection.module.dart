// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:common/common.dart' as _i107;
import 'package:injectable/injectable.dart' as _i526;
import 'package:sales/domain/usecases/print_receipt_usecase.dart' as _i478;
import 'package:settings/presentation/bloc/payment_settings/payment_settings_bloc.dart'
    as _i154;
import 'package:settings/presentation/bloc/printer_settings/printer_settings_bloc.dart'
    as _i255;

class SettingsPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i255.PrinterSettingsBloc>(() => _i255.PrinterSettingsBloc(
          gh<_i107.PrinterSettingsRepository>(),
          gh<_i478.PrintReceiptUseCase>(),
        ));
    gh.factory<_i154.PaymentSettingsBloc>(() => _i154.PaymentSettingsBloc(
          gh<_i107.GetPromptPayIdUseCase>(),
          gh<_i107.SavePromptPayIdUseCase>(),
        ));
  }
}
