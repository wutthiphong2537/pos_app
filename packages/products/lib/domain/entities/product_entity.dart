enum ProductExpiryStatus {
  none,
  ok,
  nearExpiry,
  expired,
}

class ProductEntity {
  const ProductEntity({
    required this.id,
    required this.name,
    required this.unit,
    required this.price,
    required this.stock,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.barcode,
    this.sku,
    this.categoryId,
    this.categoryName,
    this.cost,
    this.isQuickKey = false,
    this.tracksExpiry = false,
    this.expiryAlertDays,
    this.defaultShelfLifeDays,
    this.primaryLocationId,
    this.allowedLocationIds = const [],
    this.imageLocalPath,
    this.imageStoragePath,
    this.imageUrl,
    this.imageUpdatedAt,
    this.nearestExpiryDate,
    this.expiryStatus = ProductExpiryStatus.none,
  });

  final String id;
  final String? barcode;
  final String? sku;
  final String name;
  final String? categoryId;
  final String? categoryName;
  final String unit;
  final double price;
  final double? cost;
  final int stock;
  final bool isActive;
  final bool isQuickKey;
  final bool tracksExpiry;
  final int? expiryAlertDays;
  final int? defaultShelfLifeDays;
  final String? primaryLocationId;
  final List<String> allowedLocationIds;
  final String? imageLocalPath;
  final String? imageStoragePath;
  final String? imageUrl;
  final DateTime? imageUpdatedAt;
  final DateTime? nearestExpiryDate;
  final ProductExpiryStatus expiryStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasIdentifier =>
      (barcode?.isNotEmpty ?? false) || (sku?.isNotEmpty ?? false);

  bool get hasExpiryWarning =>
      tracksExpiry &&
      (expiryStatus == ProductExpiryStatus.nearExpiry ||
          expiryStatus == ProductExpiryStatus.expired);
}

ProductExpiryStatus resolveExpiryStatus({
  required bool tracksExpiry,
  required DateTime? nearestExpiryDate,
  required bool hasExpiredStock,
  required bool hasNearExpiryStock,
}) {
  if (!tracksExpiry) {
    return ProductExpiryStatus.none;
  }
  if (hasExpiredStock) {
    return ProductExpiryStatus.expired;
  }
  if (hasNearExpiryStock) {
    return ProductExpiryStatus.nearExpiry;
  }
  if (nearestExpiryDate != null) {
    return ProductExpiryStatus.ok;
  }
  return ProductExpiryStatus.none;
}
