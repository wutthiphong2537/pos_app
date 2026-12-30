// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_database/app_database.dart' as _i524;
import 'package:app_sync/app_sync.dart' as _i453;
import 'package:common/common.dart' as _i107;
import 'package:injectable/injectable.dart' as _i526;
import 'package:products/data/datasources/category/category_local_datasource.dart'
    as _i463;
import 'package:products/data/datasources/product/product_local_datasource.dart'
    as _i1016;
import 'package:products/data/excel/product_excel_codec.dart' as _i841;
import 'package:products/data/labels/product_label_pdf_generator.dart' as _i878;
import 'package:products/data/labels/shelf_label_pdf_generator.dart' as _i641;
import 'package:products/data/repositories/category_repository_impl.dart'
    as _i615;
import 'package:products/data/repositories/product_excel_repository_impl.dart'
    as _i804;
import 'package:products/data/repositories/product_repository_impl.dart'
    as _i259;
import 'package:products/data/repositories/shelf_label_print_repository_impl.dart'
    as _i994;
import 'package:products/data/storage/product_image_storage.dart' as _i842;
import 'package:products/domain/repositories/category_repository.dart' as _i249;
import 'package:products/domain/repositories/product_excel_repository.dart'
    as _i821;
import 'package:products/domain/repositories/product_repository.dart' as _i183;
import 'package:products/domain/repositories/shelf_label_print_repository.dart'
    as _i896;
import 'package:products/domain/usecases/deactivate_product_usecase.dart'
    as _i132;
import 'package:products/domain/usecases/delete_category_usecase.dart' as _i376;
import 'package:products/domain/usecases/export_import_errors_usecase.dart'
    as _i579;
import 'package:products/domain/usecases/export_product_template_usecase.dart'
    as _i410;
import 'package:products/domain/usecases/export_products_usecase.dart' as _i171;
import 'package:products/domain/usecases/find_product_for_sale_usecase.dart'
    as _i372;
import 'package:products/domain/usecases/get_active_storage_locations_usecase.dart'
    as _i848;
import 'package:products/domain/usecases/get_categories_usecase.dart' as _i366;
import 'package:products/domain/usecases/get_product_usecase.dart' as _i422;
import 'package:products/domain/usecases/import_products_usecase.dart' as _i107;
import 'package:products/domain/usecases/move_category_usecase.dart' as _i277;
import 'package:products/domain/usecases/preview_product_import_usecase.dart'
    as _i3;
import 'package:products/domain/usecases/print_product_labels_usecase.dart'
    as _i527;
import 'package:products/domain/usecases/save_category_usecase.dart' as _i706;
import 'package:products/domain/usecases/save_product_usecase.dart' as _i520;
import 'package:products/domain/usecases/shelf_label_print_usecases.dart'
    as _i156;
import 'package:products/domain/usecases/suggest_next_product_sku_usecase.dart'
    as _i912;
import 'package:products/domain/usecases/watch_active_products_usecase.dart'
    as _i686;
import 'package:products/domain/usecases/watch_categories_usecase.dart'
    as _i691;
import 'package:products/domain/usecases/watch_products_usecase.dart' as _i552;
import 'package:products/presentation/bloc/category_list/category_list_bloc.dart'
    as _i47;
import 'package:products/presentation/bloc/category_save/category_save_bloc.dart'
    as _i757;
import 'package:products/presentation/bloc/product_form/form/product_form_bloc.dart'
    as _i547;
import 'package:products/presentation/bloc/product_form/save/save_product_bloc.dart'
    as _i150;
import 'package:products/presentation/bloc/product_import_export/save/product_import_export_bloc.dart'
    as _i766;
import 'package:products/presentation/bloc/product_list/product_list_bloc.dart'
    as _i20;
import 'package:products/presentation/bloc/shelf_label_print/shelf_label_print_bloc.dart'
    as _i496;

class ProductsPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i878.ProductLabelPdfGenerator>(
        () => _i878.ProductLabelPdfGenerator());
    gh.factory<_i641.ShelfLabelPdfGenerator>(
        () => _i641.ShelfLabelPdfGenerator());
    gh.lazySingleton<_i841.ProductExcelCodec>(() => _i841.ProductExcelCodec());
    gh.lazySingleton<_i842.ProductImageStorage>(
        () => _i842.ProductImageStorage());
    gh.lazySingleton<_i1016.ProductLocalDataSource>(
        () => _i1016.ProductLocalDataSourceImpl(
              gh<_i524.ProductDao>(),
              gh<_i524.CategoryDao>(),
              gh<_i524.SyncOutboxDao>(),
              gh<_i524.ProductBatchDao>(),
              gh<_i524.ProductLocationAssignmentDao>(),
            ));
    gh.lazySingleton<_i183.ProductRepository>(() => _i259.ProductRepositoryImpl(
          gh<_i1016.ProductLocalDataSource>(),
          gh<_i842.ProductImageStorage>(),
          gh<_i524.ProductBatchDao>(),
          gh<_i524.StorageLocationDao>(),
          gh<_i524.ProductStockByLocationDao>(),
          gh<_i453.SyncService>(),
        ));
    gh.factory<_i848.GetActiveStorageLocationsUseCase>(() =>
        _i848.GetActiveStorageLocationsUseCase(gh<_i524.StorageLocationDao>()));
    gh.factory<_i132.DeactivateProductUseCase>(
        () => _i132.DeactivateProductUseCase(gh<_i183.ProductRepository>()));
    gh.factory<_i372.FindProductForSaleUseCase>(
        () => _i372.FindProductForSaleUseCase(gh<_i183.ProductRepository>()));
    gh.factory<_i422.GetProductUseCase>(
        () => _i422.GetProductUseCase(gh<_i183.ProductRepository>()));
    gh.factory<_i520.SaveProductUseCase>(
        () => _i520.SaveProductUseCase(gh<_i183.ProductRepository>()));
    gh.factory<_i912.SuggestNextProductSkuUseCase>(() =>
        _i912.SuggestNextProductSkuUseCase(gh<_i183.ProductRepository>()));
    gh.factory<_i686.WatchActiveProductsUseCase>(
        () => _i686.WatchActiveProductsUseCase(gh<_i183.ProductRepository>()));
    gh.factory<_i552.WatchProductsUseCase>(
        () => _i552.WatchProductsUseCase(gh<_i183.ProductRepository>()));
    gh.factory<_i150.SaveProductBloc>(() => _i150.SaveProductBloc(
          gh<_i520.SaveProductUseCase>(),
          gh<_i132.DeactivateProductUseCase>(),
        ));
    gh.factory<_i527.PrintProductLabelsUseCase>(
        () => _i527.PrintProductLabelsUseCase(
              gh<_i878.ProductLabelPdfGenerator>(),
              gh<_i107.PrintProfileRepository>(),
              gh<_i107.StoreSettingsRepository>(),
            ));
    gh.lazySingleton<_i463.CategoryLocalDataSource>(
        () => _i463.CategoryLocalDataSourceImpl(
              gh<_i524.CategoryDao>(),
              gh<_i524.SyncOutboxDao>(),
            ));
    gh.lazySingleton<_i896.ShelfLabelPrintRepository>(
        () => _i994.ShelfLabelPrintRepositoryImpl(
              gh<_i107.ShelfLabelRepository>(),
              gh<_i107.StoreSettingsRepository>(),
              gh<_i524.StorageLocationDao>(),
              gh<_i524.CategoryDao>(),
              gh<_i524.PromotionDao>(),
              gh<_i641.ShelfLabelPdfGenerator>(),
            ));
    gh.lazySingleton<_i821.ProductExcelRepository>(
        () => _i804.ProductExcelRepositoryImpl(
              gh<_i841.ProductExcelCodec>(),
              gh<_i183.ProductRepository>(),
              gh<_i1016.ProductLocalDataSource>(),
            ));
    gh.factory<_i156.LoadShelfLabelPrintContextUseCase>(() =>
        _i156.LoadShelfLabelPrintContextUseCase(
            gh<_i896.ShelfLabelPrintRepository>()));
    gh.factory<_i156.PrintShelfLabelsUseCase>(() =>
        _i156.PrintShelfLabelsUseCase(gh<_i896.ShelfLabelPrintRepository>()));
    gh.factory<_i579.ExportImportErrorsUseCase>(() =>
        _i579.ExportImportErrorsUseCase(gh<_i821.ProductExcelRepository>()));
    gh.factory<_i410.ExportProductTemplateUseCase>(() =>
        _i410.ExportProductTemplateUseCase(gh<_i821.ProductExcelRepository>()));
    gh.factory<_i171.ExportProductsUseCase>(
        () => _i171.ExportProductsUseCase(gh<_i821.ProductExcelRepository>()));
    gh.factory<_i107.ImportProductsUseCase>(
        () => _i107.ImportProductsUseCase(gh<_i821.ProductExcelRepository>()));
    gh.factory<_i3.PreviewProductImportUseCase>(() =>
        _i3.PreviewProductImportUseCase(gh<_i821.ProductExcelRepository>()));
    gh.lazySingleton<_i249.CategoryRepository>(() =>
        _i615.CategoryRepositoryImpl(gh<_i463.CategoryLocalDataSource>()));
    gh.factory<_i496.ShelfLabelPrintBloc>(() => _i496.ShelfLabelPrintBloc(
          gh<_i156.LoadShelfLabelPrintContextUseCase>(),
          gh<_i156.PrintShelfLabelsUseCase>(),
        ));
    gh.factory<_i376.DeleteCategoryUseCase>(
        () => _i376.DeleteCategoryUseCase(gh<_i249.CategoryRepository>()));
    gh.factory<_i366.GetCategoriesUseCase>(
        () => _i366.GetCategoriesUseCase(gh<_i249.CategoryRepository>()));
    gh.factory<_i277.MoveCategoryUseCase>(
        () => _i277.MoveCategoryUseCase(gh<_i249.CategoryRepository>()));
    gh.factory<_i706.SaveCategoryUseCase>(
        () => _i706.SaveCategoryUseCase(gh<_i249.CategoryRepository>()));
    gh.factory<_i691.WatchCategoriesUseCase>(
        () => _i691.WatchCategoriesUseCase(gh<_i249.CategoryRepository>()));
    gh.factory<_i47.CategoryListBloc>(() => _i47.CategoryListBloc(
          gh<_i691.WatchCategoriesUseCase>(),
          gh<_i277.MoveCategoryUseCase>(),
        ));
    gh.factory<_i766.ProductImportExportBloc>(
        () => _i766.ProductImportExportBloc(
              gh<_i171.ExportProductsUseCase>(),
              gh<_i410.ExportProductTemplateUseCase>(),
              gh<_i3.PreviewProductImportUseCase>(),
              gh<_i107.ImportProductsUseCase>(),
              gh<_i579.ExportImportErrorsUseCase>(),
            ));
    gh.factory<_i20.ProductListBloc>(() => _i20.ProductListBloc(
          gh<_i552.WatchProductsUseCase>(),
          gh<_i366.GetCategoriesUseCase>(),
        ));
    gh.factory<_i757.CategorySaveBloc>(() => _i757.CategorySaveBloc(
          gh<_i706.SaveCategoryUseCase>(),
          gh<_i376.DeleteCategoryUseCase>(),
        ));
    gh.factory<_i547.ProductFormBloc>(() => _i547.ProductFormBloc(
          gh<_i422.GetProductUseCase>(),
          gh<_i366.GetCategoriesUseCase>(),
          gh<_i848.GetActiveStorageLocationsUseCase>(),
          gh<_i912.SuggestNextProductSkuUseCase>(),
        ));
  }
}
