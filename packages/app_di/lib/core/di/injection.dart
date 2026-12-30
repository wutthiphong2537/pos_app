import 'dart:async';

import 'package:app_config/app_config.dart';
import 'package:app_database/app_database.dart';
import 'package:app_event_bus/app_event_bus.dart';
import 'package:app_router/app_router.dart';
import 'package:app_session/app_session.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_sync/app_sync.dart';
import 'package:authentication/authentication.dart';
import 'package:common/common.dart';
import 'package:customers/customers.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:inventory/inventory.dart';
import 'package:money_services/money_services.dart';
import 'package:products/products.dart';
import 'package:reports/reports.dart';
import 'package:sales/sales.dart';
import 'package:settings/settings.dart';
import 'package:splash/splash.dart';

import 'injection.config.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
  externalPackageModulesBefore: [
    ExternalModule(AppConfigPackageModule),
    ExternalModule(AppDatabasePackageModule),
    ExternalModule(AppEventBusPackageModule),
    ExternalModule(CommonPackageModule),
    ExternalModule(AppSessionPackageModule),
    ExternalModule(AppSyncPackageModule),
    ExternalModule(SplashPackageModule),
    ExternalModule(AuthenticationPackageModule),
    ExternalModule(AppShellPackageModule),
    ExternalModule(SalesPackageModule),
    ExternalModule(CustomersPackageModule),
    ExternalModule(ProductsPackageModule),
    ExternalModule(InventoryPackageModule),
    ExternalModule(MoneyServicesPackageModule),
    ExternalModule(ReportsPackageModule),
    ExternalModule(SettingsPackageModule),
  ],
)
Future<void> configureDependencies(String env) async {
  await getIt.init(environment: env);
}

@module
abstract class RegisterModule {
  @lazySingleton
  GoRouterAuthRefreshNotifier goRouterAuthRefreshNotifier(
    AppEventBus eventBus,
  ) => GoRouterAuthRefreshNotifier(eventBus);

  @lazySingleton
  GoRouter goRouter(GoRouterAuthRefreshNotifier refreshNotifier) =>
      AppRouter(getIt, refreshListenable: refreshNotifier).router;
}
