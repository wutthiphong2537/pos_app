// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_config/app_config.dart' as _i651;
import 'package:app_database/app_database.dart' as _i524;
import 'package:app_sync/core/di/injection.dart' as _i992;
import 'package:app_sync/data/firebase_cloud_account_service.dart' as _i542;
import 'package:app_sync/data/firebase_sync_service.dart' as _i328;
import 'package:app_sync/data/laundry_cloud_service_impl.dart' as _i750;
import 'package:app_sync/domain/cloud_account_service.dart' as _i660;
import 'package:app_sync/domain/laundry_cloud_service.dart' as _i656;
import 'package:app_sync/domain/sync_service.dart' as _i861;
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:common/common.dart' as _i107;
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:firebase_storage/firebase_storage.dart' as _i457;
import 'package:injectable/injectable.dart' as _i526;

class AppSyncPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final firebaseModule = _$FirebaseModule();
    gh.lazySingleton<_i974.FirebaseFirestore>(() => firebaseModule.firestore);
    gh.lazySingleton<_i457.FirebaseStorage>(() => firebaseModule.storage);
    gh.lazySingleton<_i59.FirebaseAuth>(() => firebaseModule.auth);
    gh.lazySingleton<_i895.Connectivity>(() => firebaseModule.connectivity);
    gh.lazySingleton<_i656.LaundryCloudService>(
        () => _i750.LaundryCloudServiceImpl(
              gh<_i524.LaundryDao>(),
              gh<_i524.CustomerDao>(),
              gh<_i974.FirebaseFirestore>(),
              gh<_i59.FirebaseAuth>(),
            ));
    gh.lazySingleton<_i660.CloudAccountService>(
        () => _i542.FirebaseCloudAccountService(
              gh<_i59.FirebaseAuth>(),
              gh<_i974.FirebaseFirestore>(),
            ));
    gh.lazySingleton<_i861.SyncService>(() => _i328.FirebaseSyncService(
          gh<_i651.AppConfig>(),
          gh<_i524.SyncOutboxDao>(),
          gh<_i524.SyncLogDao>(),
          gh<_i524.SyncEntityDao>(),
          gh<_i524.CategoryDao>(),
          gh<_i524.CustomerDao>(),
          gh<_i524.PromotionDao>(),
          gh<_i524.CouponDao>(),
          gh<_i524.ManualDiscountSettingsDao>(),
          gh<_i524.MoneyServiceDao>(),
          gh<_i524.SaleDao>(),
          gh<_i524.ProductStockByLocationDao>(),
          gh<_i107.PrintProfileRepository>(),
          gh<_i107.ShelfLabelRepository>(),
          gh<_i656.LaundryCloudService>(),
          gh<_i974.FirebaseFirestore>(),
          gh<_i457.FirebaseStorage>(),
          gh<_i59.FirebaseAuth>(),
          gh<_i895.Connectivity>(),
        ));
  }
}

class _$FirebaseModule extends _i992.FirebaseModule {}
