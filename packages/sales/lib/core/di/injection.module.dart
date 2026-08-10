// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_database/app_database.dart' as _i524;
import 'package:common/common.dart' as _i107;
import 'package:injectable/injectable.dart' as _i526;
import 'package:products/products.dart' as _i561;
import 'package:sales/data/datasources/sale/sale_local_datasource.dart'
    as _i751;
import 'package:sales/data/printers/bluetooth_receipt_printer.dart' as _i475;
import 'package:sales/data/repositories/sale_repository_impl.dart' as _i999;
import 'package:sales/domain/repositories/receipt_printer.dart' as _i798;
import 'package:sales/domain/repositories/sale_repository.dart' as _i44;
import 'package:sales/domain/usecases/complete_sale_usecase.dart' as _i310;
import 'package:sales/domain/usecases/print_receipt_usecase.dart' as _i478;
import 'package:sales/domain/usecases/sale_management_usecases.dart' as _i242;
import 'package:sales/presentation/bloc/cart/cart_bloc.dart' as _i386;
import 'package:sales/presentation/bloc/checkout/checkout_bloc.dart' as _i784;
import 'package:sales/presentation/bloc/recent_sales/recent_sales_bloc.dart'
    as _i726;
import 'package:sales/presentation/bloc/sales_catalog/sales_catalog_bloc.dart'
    as _i769;

class SalesPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i386.CartBloc>(() => _i386.CartBloc());
    gh.lazySingleton<_i798.ReceiptPrinter>(() =>
        _i475.BluetoothReceiptPrinter(gh<_i107.PrinterSettingsRepository>()));
    gh.factory<_i769.SalesCatalogBloc>(() => _i769.SalesCatalogBloc(
          gh<_i561.WatchActiveProductsUseCase>(),
          gh<_i561.GetCategoriesUseCase>(),
        ));
    gh.lazySingleton<_i751.SaleLocalDataSource>(
        () => _i751.SaleLocalDataSourceImpl(
              gh<_i524.SaleDao>(),
              gh<_i524.ProductDao>(),
              gh<_i524.SyncOutboxDao>(),
            ));
    gh.factory<_i478.PrintReceiptUseCase>(
        () => _i478.PrintReceiptUseCase(gh<_i798.ReceiptPrinter>()));
    gh.lazySingleton<_i44.SaleRepository>(
        () => _i999.SaleRepositoryImpl(gh<_i751.SaleLocalDataSource>()));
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
    gh.factory<_i784.CheckoutBloc>(
        () => _i784.CheckoutBloc(gh<_i310.CompleteSaleUseCase>()));
  }
}
