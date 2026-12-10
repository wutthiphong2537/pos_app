import 'package:app_config/app_config.dart';

class FirestorePaths {
  const FirestorePaths(this._storeId);

  final String _storeId;

  String get storeDoc => 'stores/$_storeId';

  String productsCollection() => '$storeDoc/products';

  String productDoc(String productId) => '${productsCollection()}/$productId';

  String categoriesCollection() => '$storeDoc/categories';

  String categoryDoc(String categoryId) => '${categoriesCollection()}/$categoryId';

  String salesCollection() => '$storeDoc/sales';

  String saleDoc(String saleId) => '${salesCollection()}/$saleId';

  String productBatchesCollection() => '$storeDoc/product_batches';

  String productBatchDoc(String batchId) =>
      '${productBatchesCollection()}/$batchId';

  String storageLocationsCollection() => '$storeDoc/storage_locations';

  String storageLocationDoc(String locationId) =>
      '${storageLocationsCollection()}/$locationId';

  String productStockByLocationCollection() =>
      '$storeDoc/product_stock_by_location';

  String productStockByLocationDoc(String id) =>
      '${productStockByLocationCollection()}/$id';

  String productLocationAssignmentsCollection() =>
      '$storeDoc/product_location_assignments';

  String productLocationAssignmentDoc(String id) =>
      '${productLocationAssignmentsCollection()}/$id';

  String productImageStoragePath(String productId, String extension) =>
      'stores/$_storeId/products/$productId/image$extension';

  String customersCollection() => '$storeDoc/customers';

  String customerDoc(String customerId) =>
      '${customersCollection()}/$customerId';

  String customersCounterDoc() => '$storeDoc/counters/customers';

  String loyaltySettingsDoc() => '$storeDoc/settings/loyalty';

  String receiptSettingsDoc() => '$storeDoc/settings/receipt';

  String moneyServiceSettingsDoc() => '$storeDoc/settings/money_services';

  String moneyServiceOrdersCollection() => '$storeDoc/money_service_orders';

  String moneyServiceOrderDoc(String orderId) =>
      '${moneyServiceOrdersCollection()}/$orderId';

  String moneyServiceOrdersCounterDoc() =>
      '$storeDoc/counters/money_service_orders';
}

FirestorePaths firestorePaths(AppConfig config) =>
    FirestorePaths(config.storeId);
