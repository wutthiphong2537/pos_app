// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_database/app_database.dart' as _i524;
import 'package:injectable/injectable.dart' as _i526;
import 'package:inventory/data/repositories/inventory_repository_impl.dart'
    as _i155;
import 'package:inventory/domain/repositories/inventory_repository.dart'
    as _i192;
import 'package:inventory/domain/usecases/inventory_usecases.dart' as _i947;
import 'package:inventory/presentation/bloc/inventory/inventory_bloc.dart'
    as _i529;

class InventoryPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i192.InventoryRepository>(
        () => _i155.InventoryRepositoryImpl(
              gh<_i524.ProductDao>(),
              gh<_i524.CategoryDao>(),
              gh<_i524.SaleDao>(),
              gh<_i524.SyncOutboxDao>(),
            ));
    gh.factory<_i947.WatchInventoryProductsUseCase>(() =>
        _i947.WatchInventoryProductsUseCase(gh<_i192.InventoryRepository>()));
    gh.factory<_i947.AdjustStockUseCase>(
        () => _i947.AdjustStockUseCase(gh<_i192.InventoryRepository>()));
    gh.factory<_i529.InventoryBloc>(() => _i529.InventoryBloc(
          gh<_i947.WatchInventoryProductsUseCase>(),
          gh<_i947.AdjustStockUseCase>(),
        ));
  }
}
