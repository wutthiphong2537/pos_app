// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_database/app_database.dart' as _i524;
import 'package:injectable/injectable.dart' as _i526;
import 'package:inventory/data/repositories/inventory_repository_impl.dart'
    as _i155;
import 'package:inventory/data/repositories/storage_location_repository_impl.dart'
    as _i631;
import 'package:inventory/domain/repositories/inventory_repository.dart'
    as _i192;
import 'package:inventory/domain/repositories/storage_location_repository.dart'
    as _i835;
import 'package:inventory/domain/usecases/inventory_usecases.dart' as _i947;
import 'package:inventory/domain/usecases/storage_location_usecases.dart'
    as _i491;
import 'package:inventory/domain/usecases/watch_stock_alerts_usecase.dart'
    as _i911;
import 'package:inventory/location_count/data/repositories/location_count_repository_impl.dart'
    as _i344;
import 'package:inventory/location_count/domain/repositories/location_count_repository.dart'
    as _i752;
import 'package:inventory/location_count/domain/usecases/location_count_usecases.dart'
    as _i210;
import 'package:inventory/location_count/presentation/bloc/location_count/location_count_bloc.dart'
    as _i288;
import 'package:inventory/location_labels/data/location_labels_pdf_generator.dart'
    as _i64;
import 'package:inventory/location_labels/domain/usecases/generate_location_labels_pdf_usecase.dart'
    as _i675;
import 'package:inventory/location_products/data/repositories/location_products_repository_impl.dart'
    as _i613;
import 'package:inventory/location_products/domain/repositories/location_products_repository.dart'
    as _i1010;
import 'package:inventory/location_products/domain/usecases/location_products_usecases.dart'
    as _i852;
import 'package:inventory/location_products/presentation/bloc/location_products/location_products_bloc.dart'
    as _i950;
import 'package:inventory/presentation/bloc/inventory/inventory_bloc.dart'
    as _i529;
import 'package:inventory/presentation/bloc/stock_alerts/stock_alerts_bloc.dart'
    as _i441;
import 'package:inventory/presentation/bloc/storage_location_list/storage_location_list_bloc.dart'
    as _i876;
import 'package:inventory/presentation/bloc/storage_location_save/storage_location_save_bloc.dart'
    as _i732;
import 'package:products/domain/usecases/get_product_usecase.dart' as _i422;
import 'package:products/products.dart' as _i561;

class InventoryPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i210.ParseLocationScanUseCase>(
        () => _i210.ParseLocationScanUseCase());
    gh.factory<_i64.LocationLabelsPdfGenerator>(
        () => _i64.LocationLabelsPdfGenerator());
    gh.factory<_i675.GenerateLocationLabelsPdfUseCase>(() =>
        _i675.GenerateLocationLabelsPdfUseCase(
            gh<_i64.LocationLabelsPdfGenerator>()));
    gh.lazySingleton<_i835.StorageLocationRepository>(
        () => _i631.StorageLocationRepositoryImpl(
              gh<_i524.StorageLocationDao>(),
              gh<_i524.SyncOutboxDao>(),
            ));
    gh.lazySingleton<_i1010.LocationProductsRepository>(
        () => _i613.LocationProductsRepositoryImpl(
              gh<_i524.ProductLocationAssignmentDao>(),
              gh<_i524.ProductDao>(),
              gh<_i524.SyncOutboxDao>(),
            ));
    gh.factory<_i852.GetLocationAssignedProductsUseCase>(() =>
        _i852.GetLocationAssignedProductsUseCase(
            gh<_i1010.LocationProductsRepository>()));
    gh.factory<_i852.ResolveProductForLocationUseCase>(() =>
        _i852.ResolveProductForLocationUseCase(
            gh<_i1010.LocationProductsRepository>()));
    gh.factory<_i852.AddProductToLocationUseCase>(() =>
        _i852.AddProductToLocationUseCase(
            gh<_i1010.LocationProductsRepository>()));
    gh.factory<_i852.RemoveProductFromLocationUseCase>(() =>
        _i852.RemoveProductFromLocationUseCase(
            gh<_i1010.LocationProductsRepository>()));
    gh.lazySingleton<_i192.InventoryRepository>(
        () => _i155.InventoryRepositoryImpl(
              gh<_i524.ProductDao>(),
              gh<_i524.CategoryDao>(),
              gh<_i524.SaleDao>(),
              gh<_i524.SyncOutboxDao>(),
              gh<_i524.ProductBatchDao>(),
              gh<_i524.StorageLocationDao>(),
              gh<_i524.ProductStockByLocationDao>(),
            ));
    gh.factory<_i947.WatchInventoryProductsUseCase>(() =>
        _i947.WatchInventoryProductsUseCase(gh<_i192.InventoryRepository>()));
    gh.factory<_i947.AdjustStockUseCase>(
        () => _i947.AdjustStockUseCase(gh<_i192.InventoryRepository>()));
    gh.factory<_i911.WatchStockAlertsUseCase>(
        () => _i911.WatchStockAlertsUseCase(gh<_i192.InventoryRepository>()));
    gh.factory<_i491.WatchStorageLocationsUseCase>(() =>
        _i491.WatchStorageLocationsUseCase(
            gh<_i835.StorageLocationRepository>()));
    gh.factory<_i491.GetActiveStorageLocationsUseCase>(() =>
        _i491.GetActiveStorageLocationsUseCase(
            gh<_i835.StorageLocationRepository>()));
    gh.factory<_i491.SaveStorageLocationUseCase>(() =>
        _i491.SaveStorageLocationUseCase(
            gh<_i835.StorageLocationRepository>()));
    gh.factory<_i491.DeleteStorageLocationUseCase>(() =>
        _i491.DeleteStorageLocationUseCase(
            gh<_i835.StorageLocationRepository>()));
    gh.factory<_i852.GetStorageLocationByIdUseCase>(() =>
        _i852.GetStorageLocationByIdUseCase(
            gh<_i835.StorageLocationRepository>()));
    gh.factory<_i876.StorageLocationListBloc>(() =>
        _i876.StorageLocationListBloc(
            gh<_i491.WatchStorageLocationsUseCase>()));
    gh.lazySingleton<_i752.LocationCountRepository>(
        () => _i344.LocationCountRepositoryImpl(
              gh<_i524.LocationCountDao>(),
              gh<_i835.StorageLocationRepository>(),
              gh<_i192.InventoryRepository>(),
              gh<_i422.GetProductUseCase>(),
            ));
    gh.factory<_i441.StockAlertsBloc>(
        () => _i441.StockAlertsBloc(gh<_i911.WatchStockAlertsUseCase>()));
    gh.factory<_i529.InventoryBloc>(() => _i529.InventoryBloc(
          gh<_i947.WatchInventoryProductsUseCase>(),
          gh<_i947.AdjustStockUseCase>(),
        ));
    gh.factory<_i732.StorageLocationSaveBloc>(
        () => _i732.StorageLocationSaveBloc(
              gh<_i491.SaveStorageLocationUseCase>(),
              gh<_i491.DeleteStorageLocationUseCase>(),
            ));
    gh.factory<_i950.LocationProductsBloc>(() => _i950.LocationProductsBloc(
          gh<_i852.GetStorageLocationByIdUseCase>(),
          gh<_i852.GetLocationAssignedProductsUseCase>(),
          gh<_i852.ResolveProductForLocationUseCase>(),
          gh<_i852.AddProductToLocationUseCase>(),
          gh<_i852.RemoveProductFromLocationUseCase>(),
        ));
    gh.factory<_i210.GetProductsAtLocationUseCase>(() =>
        _i210.GetProductsAtLocationUseCase(
            gh<_i752.LocationCountRepository>()));
    gh.factory<_i210.SubmitLocationCountUseCase>(() =>
        _i210.SubmitLocationCountUseCase(gh<_i752.LocationCountRepository>()));
    gh.factory<_i288.LocationCountBloc>(() => _i288.LocationCountBloc(
          gh<_i210.GetProductsAtLocationUseCase>(),
          gh<_i210.SubmitLocationCountUseCase>(),
          gh<_i210.ParseLocationScanUseCase>(),
          gh<_i561.FindProductForSaleUseCase>(),
        ));
  }
}
