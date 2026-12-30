import 'package:app_config/app_config.dart';

class FirestorePaths {
  const FirestorePaths(this._storeId);

  final String _storeId;

  String get storeDoc => 'stores/$_storeId';

  String productsCollection() => '$storeDoc/products';

  String productDoc(String productId) => '${productsCollection()}/$productId';

  String categoriesCollection() => '$storeDoc/categories';

  String categoryDoc(String categoryId) =>
      '${categoriesCollection()}/$categoryId';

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

  String promotionsCollection() => '$storeDoc/promotions';

  String promotionDoc(String promotionId) =>
      '${promotionsCollection()}/$promotionId';

  String couponCampaignsCollection() => '$storeDoc/coupon_campaigns';

  String couponCampaignDoc(String campaignId) =>
      '${couponCampaignsCollection()}/$campaignId';

  String couponsCollection() => '$storeDoc/coupons';

  String couponDoc(String code) => '${couponsCollection()}/$code';

  String couponRedemptionsCollection() => '$storeDoc/coupon_redemptions';

  String couponRedemptionDoc(String id) =>
      '${couponRedemptionsCollection()}/$id';

  String customersCollection() => '$storeDoc/customers';

  String customerDoc(String customerId) =>
      '${customersCollection()}/$customerId';

  String customerPointLedgerCollection() => '$storeDoc/customer_point_ledger';

  String customerPointLedgerDoc(String entryId) =>
      '${customerPointLedgerCollection()}/$entryId';

  String customersCounterDoc() => '$storeDoc/counters/customers';

  String loyaltySettingsDoc() => '$storeDoc/settings/loyalty';

  String manualDiscountSettingsDoc() => '$storeDoc/settings/manual_discount';

  String receiptSettingsDoc() => '$storeDoc/settings/receipt';

  String shelfLabelSettingsDoc() => '$storeDoc/settings/shelf_label';

  String receiptCouponSettingsDoc() => '$storeDoc/settings/receipt_coupon';

  String moneyServiceSettingsDoc() => '$storeDoc/settings/money_services';

  String moneyServiceOrdersCollection() => '$storeDoc/money_service_orders';

  String moneyServiceOrderDoc(String orderId) =>
      '${moneyServiceOrdersCollection()}/$orderId';

  String moneyServiceOrdersCounterDoc() =>
      '$storeDoc/counters/money_service_orders';

  String journalEntriesCollection() => '$storeDoc/journal_entries';

  /// Deterministic id: `sale_{saleId}`, `money_service_{orderId}`, …
  String journalEntryDoc(String sourceType, String sourceId) =>
      '${journalEntriesCollection()}/${sourceType}_$sourceId';
}

FirestorePaths firestorePaths(AppConfig config) =>
    FirestorePaths(config.storeId);
