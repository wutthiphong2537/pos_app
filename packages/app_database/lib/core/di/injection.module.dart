// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_database/core/di/injection.dart' as _i137;
import 'package:app_database/daos/category_dao.dart' as _i890;
import 'package:app_database/daos/coupon_dao.dart' as _i897;
import 'package:app_database/daos/customer_dao.dart' as _i534;
import 'package:app_database/daos/laundry_dao.dart' as _i671;
import 'package:app_database/daos/location_count_dao.dart' as _i713;
import 'package:app_database/daos/manual_discount_settings_dao.dart' as _i546;
import 'package:app_database/daos/money_service_dao.dart' as _i345;
import 'package:app_database/daos/product_batch_dao.dart' as _i172;
import 'package:app_database/daos/product_dao.dart' as _i302;
import 'package:app_database/daos/product_location_assignment_dao.dart'
    as _i150;
import 'package:app_database/daos/product_stock_by_location_dao.dart' as _i95;
import 'package:app_database/daos/promotion_dao.dart' as _i267;
import 'package:app_database/daos/sale_dao.dart' as _i743;
import 'package:app_database/daos/staff_dao.dart' as _i413;
import 'package:app_database/daos/storage_location_dao.dart' as _i43;
import 'package:app_database/daos/sync_entity_dao.dart' as _i655;
import 'package:app_database/daos/sync_log_dao.dart' as _i254;
import 'package:app_database/daos/sync_outbox_dao.dart' as _i165;
import 'package:app_database/database/app_database.dart' as _i632;
import 'package:injectable/injectable.dart' as _i526;

class AppDatabasePackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final appDatabaseRegisterModule = _$AppDatabaseRegisterModule();
    gh.lazySingleton<_i632.AppDatabase>(
        () => appDatabaseRegisterModule.appDatabase());
    gh.lazySingleton<_i890.CategoryDao>(
        () => appDatabaseRegisterModule.categoryDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i302.ProductDao>(
        () => appDatabaseRegisterModule.productDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i43.StorageLocationDao>(() =>
        appDatabaseRegisterModule.storageLocationDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i95.ProductStockByLocationDao>(() =>
        appDatabaseRegisterModule
            .productStockByLocationDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i150.ProductLocationAssignmentDao>(() =>
        appDatabaseRegisterModule
            .productLocationAssignmentDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i172.ProductBatchDao>(() =>
        appDatabaseRegisterModule.productBatchDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i743.SaleDao>(
        () => appDatabaseRegisterModule.saleDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i413.StaffDao>(
        () => appDatabaseRegisterModule.staffDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i534.CustomerDao>(
        () => appDatabaseRegisterModule.customerDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i671.LaundryDao>(
        () => appDatabaseRegisterModule.laundryDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i345.MoneyServiceDao>(() =>
        appDatabaseRegisterModule.moneyServiceDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i267.PromotionDao>(
        () => appDatabaseRegisterModule.promotionDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i897.CouponDao>(
        () => appDatabaseRegisterModule.couponDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i546.ManualDiscountSettingsDao>(() =>
        appDatabaseRegisterModule
            .manualDiscountSettingsDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i165.SyncOutboxDao>(
        () => appDatabaseRegisterModule.syncOutboxDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i254.SyncLogDao>(
        () => appDatabaseRegisterModule.syncLogDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i655.SyncEntityDao>(
        () => appDatabaseRegisterModule.syncEntityDao(gh<_i632.AppDatabase>()));
    gh.lazySingleton<_i713.LocationCountDao>(() =>
        appDatabaseRegisterModule.locationCountDao(gh<_i632.AppDatabase>()));
  }
}

class _$AppDatabaseRegisterModule extends _i137.AppDatabaseRegisterModule {}
