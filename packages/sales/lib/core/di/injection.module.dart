// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_database/app_database.dart' as _i524;
import 'package:app_sync/app_sync.dart' as _i453;
import 'package:common/common.dart' as _i107;
import 'package:injectable/injectable.dart' as _i526;
import 'package:products/domain/usecases/get_product_usecase.dart' as _i422;
import 'package:products/products.dart' as _i561;
import 'package:sales/data/datasources/sale/sale_local_datasource.dart'
    as _i751;
import 'package:sales/data/printers/bluetooth_receipt_printer.dart' as _i475;
import 'package:sales/data/printers/device_receipt_printer.dart' as _i445;
import 'package:sales/data/printers/imin_built_in_printer.dart' as _i267;
import 'package:sales/data/repositories/coupon_repository_impl.dart' as _i945;
import 'package:sales/data/repositories/customer_repository_impl.dart' as _i40;
import 'package:sales/data/repositories/laundry_repository_impl.dart' as _i554;
import 'package:sales/data/repositories/manual_discount_repository_impl.dart'
    as _i980;
import 'package:sales/data/repositories/promotion_repository_impl.dart'
    as _i303;
import 'package:sales/data/repositories/sale_repository_impl.dart' as _i999;
import 'package:sales/data/repositories/sales_display_preferences_impl.dart'
    as _i178;
import 'package:sales/domain/repositories/coupon_repository.dart' as _i338;
import 'package:sales/domain/repositories/customer_repository.dart' as _i639;
import 'package:sales/domain/repositories/laundry_repository.dart' as _i434;
import 'package:sales/domain/repositories/manual_discount_repository.dart'
    as _i809;
import 'package:sales/domain/repositories/promotion_repository.dart' as _i296;
import 'package:sales/domain/repositories/receipt_printer.dart' as _i798;
import 'package:sales/domain/repositories/sale_repository.dart' as _i44;
import 'package:sales/domain/repositories/sales_display_preferences.dart'
    as _i521;
import 'package:sales/domain/usecases/complete_sale_usecase.dart' as _i310;
import 'package:sales/domain/usecases/open_cash_drawer_usecase.dart' as _i331;
import 'package:sales/domain/usecases/print_coupon_usecase.dart' as _i888;
import 'package:sales/domain/usecases/print_receipt_coupon_usecase.dart'
    as _i839;
import 'package:sales/domain/usecases/print_receipt_usecase.dart' as _i478;
import 'package:sales/domain/usecases/sale_management_usecases.dart' as _i242;
import 'package:sales/presentation/bloc/cart/cart_bloc.dart' as _i386;
import 'package:sales/presentation/bloc/checkout/checkout_bloc.dart' as _i784;
import 'package:sales/presentation/bloc/recent_sales/recent_sales_bloc.dart'
    as _i726;
import 'package:sales/presentation/bloc/sales_catalog/sales_catalog_bloc.dart'
    as _i769;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

class SalesPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i267.IminBuiltInPrinter>(
        () => _i267.IminBuiltInPrinter());
    gh.lazySingleton<_i338.CouponRepository>(() => _i945.CouponRepositoryImpl(
          gh<_i524.CouponDao>(),
          gh<_i524.SyncOutboxDao>(),
          gh<_i453.SyncService>(),
        ));
    gh.lazySingleton<_i434.LaundryRepository>(() => _i554.LaundryRepositoryImpl(
          gh<_i524.LaundryDao>(),
          gh<_i524.SaleDao>(),
          gh<_i453.LaundryCloudService>(),
        ));
    gh.lazySingleton<_i809.ManualDiscountRepository>(
        () => _i980.ManualDiscountRepositoryImpl(
              gh<_i524.ManualDiscountSettingsDao>(),
              gh<_i524.SyncOutboxDao>(),
              gh<_i453.SyncService>(),
              gh<_i453.CloudAccountService>(),
            ));
    gh.lazySingleton<_i475.BluetoothReceiptPrinter>(() =>
        _i475.BluetoothReceiptPrinter(gh<_i107.PrinterSettingsRepository>()));
    gh.lazySingleton<_i521.SalesDisplayPreferences>(
        () => _i178.SalesDisplayPreferencesImpl(gh<_i460.SharedPreferences>()));
    gh.factory<_i769.SalesCatalogBloc>(() => _i769.SalesCatalogBloc(
          gh<_i561.WatchActiveProductsUseCase>(),
          gh<_i561.GetCategoriesUseCase>(),
          gh<_i521.SalesDisplayPreferences>(),
        ));
    gh.lazySingleton<_i296.PromotionRepository>(
        () => _i303.PromotionRepositoryImpl(gh<_i524.PromotionDao>()));
    gh.lazySingleton<_i639.CustomerRepository>(
        () => _i40.CustomerRepositoryImpl(
              gh<_i524.CustomerDao>(),
              gh<_i524.SyncOutboxDao>(),
              gh<_i453.SyncService>(),
            ));
    gh.lazySingleton<_i798.ReceiptPrinter>(() => _i445.DeviceReceiptPrinter(
          gh<_i267.IminBuiltInPrinter>(),
          gh<_i475.BluetoothReceiptPrinter>(),
          gh<_i107.PrinterSettingsRepository>(),
          gh<_i107.StoreSettingsRepository>(),
          gh<_i107.PrintProfileRepository>(),
        ));
    gh.factory<_i888.PrintCouponUseCase>(() => _i888.PrintCouponUseCase(
          gh<_i798.ReceiptPrinter>(),
          gh<_i107.StoreSettingsRepository>(),
        ));
    gh.lazySingleton<_i751.SaleLocalDataSource>(
        () => _i751.SaleLocalDataSourceImpl(
              gh<_i524.SaleDao>(),
              gh<_i524.ProductDao>(),
              gh<_i524.SyncOutboxDao>(),
              gh<_i524.ProductBatchDao>(),
              gh<_i524.ProductStockByLocationDao>(),
              gh<_i524.CustomerDao>(),
              gh<_i296.PromotionRepository>(),
              gh<_i809.ManualDiscountRepository>(),
              gh<_i338.CouponRepository>(),
              gh<_i524.CouponDao>(),
              gh<_i453.CloudAccountService>(),
              gh<_i524.LaundryDao>(),
            ));
    gh.factory<_i386.CartBloc>(() => _i386.CartBloc(
          gh<_i296.PromotionRepository>(),
          gh<_i809.ManualDiscountRepository>(),
          gh<_i338.CouponRepository>(),
          gh<_i434.LaundryRepository>(),
          gh<_i422.GetProductUseCase>(),
          gh<_i639.CustomerRepository>(),
        ));
    gh.lazySingleton<_i44.SaleRepository>(() => _i999.SaleRepositoryImpl(
          gh<_i751.SaleLocalDataSource>(),
          gh<_i453.SyncService>(),
          gh<_i434.LaundryRepository>(),
        ));
    gh.factory<_i331.OpenCashDrawerUseCase>(
        () => _i331.OpenCashDrawerUseCase(gh<_i798.ReceiptPrinter>()));
    gh.factory<_i478.PrintReceiptUseCase>(
        () => _i478.PrintReceiptUseCase(gh<_i798.ReceiptPrinter>()));
    gh.factory<_i839.PrintReceiptCouponUseCase>(
        () => _i839.PrintReceiptCouponUseCase(
              gh<_i338.CouponRepository>(),
              gh<_i44.SaleRepository>(),
              gh<_i888.PrintCouponUseCase>(),
            ));
    gh.factory<_i310.CompleteSaleUseCase>(
        () => _i310.CompleteSaleUseCase(gh<_i44.SaleRepository>()));
    gh.factory<_i242.GetRecentSalesUseCase>(
        () => _i242.GetRecentSalesUseCase(gh<_i44.SaleRepository>()));
    gh.factory<_i242.VoidSaleUseCase>(
        () => _i242.VoidSaleUseCase(gh<_i44.SaleRepository>()));
    gh.factory<_i726.RecentSalesBloc>(() => _i726.RecentSalesBloc(
          gh<_i242.GetRecentSalesUseCase>(),
          gh<_i242.VoidSaleUseCase>(),
        ));
    gh.factory<_i784.CheckoutBloc>(() => _i784.CheckoutBloc(
          gh<_i310.CompleteSaleUseCase>(),
          gh<_i331.OpenCashDrawerUseCase>(),
          gh<_i107.PrintProfileRepository>(),
        ));
  }
}
