// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_database/app_database.dart' as _i524;
import 'package:app_sync/app_sync.dart' as _i453;
import 'package:common/common.dart' as _i107;
import 'package:injectable/injectable.dart' as _i526;
import 'package:money_services/data/printers/money_service_printer_impl.dart'
    as _i475;
import 'package:money_services/data/repositories/money_service_repository_impl.dart'
    as _i91;
import 'package:money_services/domain/repositories/money_service_printer.dart'
    as _i638;
import 'package:money_services/domain/repositories/money_service_repository.dart'
    as _i911;
import 'package:money_services/domain/usecases/money_service_usecases.dart'
    as _i849;
import 'package:money_services/domain/usecases/print_money_service_slip_usecase.dart'
    as _i59;
import 'package:money_services/presentation/bloc/confirm_order/money_service_confirm_bloc.dart'
    as _i540;
import 'package:money_services/presentation/bloc/history/money_service_history_bloc.dart'
    as _i178;
import 'package:money_services/presentation/bloc/order_form/money_service_form_bloc.dart'
    as _i416;
import 'package:sales/data/printers/imin_built_in_printer.dart' as _i267;

class MoneyServicesPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i638.MoneyServicePrinter>(
        () => _i475.MoneyServicePrinterImpl(
              gh<_i267.IminBuiltInPrinter>(),
              gh<_i107.PrintProfileRepository>(),
              gh<_i107.StoreSettingsRepository>(),
            ));
    gh.lazySingleton<_i911.MoneyServiceRepository>(
        () => _i91.MoneyServiceRepositoryImpl(
              gh<_i524.MoneyServiceDao>(),
              gh<_i453.SyncService>(),
            ));
    gh.factory<_i59.PrintMoneyServiceSlipUseCase>(() =>
        _i59.PrintMoneyServiceSlipUseCase(gh<_i638.MoneyServicePrinter>()));
    gh.factory<_i849.GetMoneyServiceSettingsUseCase>(() =>
        _i849.GetMoneyServiceSettingsUseCase(
            gh<_i911.MoneyServiceRepository>()));
    gh.factory<_i849.CreateMoneyServiceOrderUseCase>(() =>
        _i849.CreateMoneyServiceOrderUseCase(
            gh<_i911.MoneyServiceRepository>()));
    gh.factory<_i849.WatchTodayMoneyServiceOrdersUseCase>(() =>
        _i849.WatchTodayMoneyServiceOrdersUseCase(
            gh<_i911.MoneyServiceRepository>()));
    gh.factory<_i540.MoneyServiceConfirmBloc>(
        () => _i540.MoneyServiceConfirmBloc(
              gh<_i849.CreateMoneyServiceOrderUseCase>(),
              gh<_i59.PrintMoneyServiceSlipUseCase>(),
            ));
    gh.factory<_i178.MoneyServiceHistoryBloc>(
        () => _i178.MoneyServiceHistoryBloc(
              gh<_i849.WatchTodayMoneyServiceOrdersUseCase>(),
              gh<_i59.PrintMoneyServiceSlipUseCase>(),
            ));
    gh.factory<_i416.MoneyServiceFormBloc>(() =>
        _i416.MoneyServiceFormBloc(gh<_i849.GetMoneyServiceSettingsUseCase>()));
  }
}
