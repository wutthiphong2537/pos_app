import 'package:injectable/injectable.dart';

import '../../daos/category_dao.dart';
import '../../daos/coupon_dao.dart';
import '../../daos/customer_dao.dart';
import '../../daos/laundry_dao.dart';
import '../../daos/location_count_dao.dart';
import '../../daos/manual_discount_settings_dao.dart';
import '../../daos/money_service_dao.dart';
import '../../daos/product_batch_dao.dart';
import '../../daos/product_dao.dart';
import '../../daos/product_location_assignment_dao.dart';
import '../../daos/product_stock_by_location_dao.dart';
import '../../daos/promotion_dao.dart';
import '../../daos/sale_dao.dart';
import '../../daos/staff_dao.dart';
import '../../daos/storage_location_dao.dart';
import '../../daos/sync_entity_dao.dart';
import '../../daos/sync_log_dao.dart';
import '../../daos/sync_outbox_dao.dart';
import '../../database/app_database.dart';

@InjectableInit.microPackage()
void initMicroPackage() {}

@module
abstract class AppDatabaseRegisterModule {
  @lazySingleton
  AppDatabase appDatabase() => AppDatabase();

  @lazySingleton
  CategoryDao categoryDao(AppDatabase database) => database.categoryDao;

  @lazySingleton
  ProductDao productDao(AppDatabase database) => database.productDao;

  @lazySingleton
  StorageLocationDao storageLocationDao(AppDatabase database) =>
      database.storageLocationDao;

  @lazySingleton
  ProductStockByLocationDao productStockByLocationDao(AppDatabase database) =>
      database.productStockByLocationDao;

  @lazySingleton
  ProductLocationAssignmentDao productLocationAssignmentDao(
    AppDatabase database,
  ) => database.productLocationAssignmentDao;

  @lazySingleton
  ProductBatchDao productBatchDao(AppDatabase database) =>
      database.productBatchDao;

  @lazySingleton
  SaleDao saleDao(AppDatabase database) => database.saleDao;

  @lazySingleton
  StaffDao staffDao(AppDatabase database) => database.staffDao;

  @lazySingleton
  CustomerDao customerDao(AppDatabase database) => database.customerDao;

  @lazySingleton
  LaundryDao laundryDao(AppDatabase database) => database.laundryDao;

  @lazySingleton
  MoneyServiceDao moneyServiceDao(AppDatabase database) =>
      database.moneyServiceDao;

  @lazySingleton
  PromotionDao promotionDao(AppDatabase database) => database.promotionDao;

  @lazySingleton
  CouponDao couponDao(AppDatabase database) => database.couponDao;

  @lazySingleton
  ManualDiscountSettingsDao manualDiscountSettingsDao(AppDatabase database) =>
      database.manualDiscountSettingsDao;

  @lazySingleton
  SyncOutboxDao syncOutboxDao(AppDatabase database) => database.syncOutboxDao;

  @lazySingleton
  SyncLogDao syncLogDao(AppDatabase database) => database.syncLogDao;

  @lazySingleton
  SyncEntityDao syncEntityDao(AppDatabase database) => database.syncEntityDao;

  @lazySingleton
  LocationCountDao locationCountDao(AppDatabase database) =>
      database.locationCountDao;
}
