// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:app_config/app_config.dart' as _i651;
import 'package:app_database/app_database.dart' as _i524;
import 'package:app_event_bus/app_event_bus.dart' as _i547;
import 'package:app_router/app_router.dart' as _i253;
import 'package:app_session/app_session.dart' as _i353;
import 'package:app_shell/app_shell.dart' as _i671;
import 'package:app_sync/app_sync.dart' as _i453;
import 'package:authentication/authentication.dart' as _i6;
import 'package:common/common.dart' as _i107;
import 'package:customers/customers.dart' as _i856;
import 'package:get_it/get_it.dart' as _i174;
import 'package:go_router/go_router.dart' as _i583;
import 'package:injectable/injectable.dart' as _i526;
import 'package:inventory/inventory.dart' as _i781;
import 'package:money_services/money_services.dart' as _i36;
import 'package:products/products.dart' as _i561;
import 'package:reports/reports.dart' as _i363;
import 'package:sales/sales.dart' as _i1060;
import 'package:settings/settings.dart' as _i133;
import 'package:splash/splash.dart' as _i674;

import 'injection.dart' as _i464;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    await _i651.AppConfigPackageModule().init(gh);
    await _i524.AppDatabasePackageModule().init(gh);
    await _i547.AppEventBusPackageModule().init(gh);
    await _i107.CommonPackageModule().init(gh);
    await _i353.AppSessionPackageModule().init(gh);
    await _i453.AppSyncPackageModule().init(gh);
    await _i674.SplashPackageModule().init(gh);
    await _i6.AuthenticationPackageModule().init(gh);
    await _i671.AppShellPackageModule().init(gh);
    await _i1060.SalesPackageModule().init(gh);
    await _i856.CustomersPackageModule().init(gh);
    await _i561.ProductsPackageModule().init(gh);
    await _i781.InventoryPackageModule().init(gh);
    await _i36.MoneyServicesPackageModule().init(gh);
    await _i363.ReportsPackageModule().init(gh);
    await _i133.SettingsPackageModule().init(gh);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i253.GoRouterAuthRefreshNotifier>(
      () => registerModule.goRouterAuthRefreshNotifier(gh<_i547.AppEventBus>()),
    );
    gh.lazySingleton<_i583.GoRouter>(
      () => registerModule.goRouter(gh<_i253.GoRouterAuthRefreshNotifier>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i464.RegisterModule {}
