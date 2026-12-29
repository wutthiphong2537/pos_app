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
    this.isVatable = true,
    this.earnsPoints = true,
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
  final bool isVatable;
  final bool earnsPoints;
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

  ProductEntity copyWith({
    String? id,
    String? barcode,
    String? sku,
    String? name,
    String? categoryId,
    String? categoryName,
    String? unit,
    double? price,
    double? cost,
    int? stock,
    bool? isActive,
    bool? isQuickKey,
    bool? isVatable,
    bool? earnsPoints,
    bool? tracksExpiry,
    int? expiryAlertDays,
    int? defaultShelfLifeDays,
    String? primaryLocationId,
    List<String>? allowedLocationIds,
    String? imageLocalPath,
    String? imageStoragePath,
    String? imageUrl,
    DateTime? imageUpdatedAt,
    DateTime? nearestExpiryDate,
    ProductExpiryStatus? expiryStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductEntity(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      stock: stock ?? this.stock,
      isActive: isActive ?? this.isActive,
      isQuickKey: isQuickKey ?? this.isQuickKey,
      isVatable: isVatable ?? this.isVatable,
      earnsPoints: earnsPoints ?? this.earnsPoints,
      tracksExpiry: tracksExpiry ?? this.tracksExpiry,
      expiryAlertDays: expiryAlertDays ?? this.expiryAlertDays,
      defaultShelfLifeDays: defaultShelfLifeDays ?? this.defaultShelfLifeDays,
      primaryLocationId: primaryLocationId ?? this.primaryLocationId,
      allowedLocationIds: allowedLocationIds ?? this.allowedLocationIds,
      imageLocalPath: imageLocalPath ?? this.imageLocalPath,
      imageStoragePath: imageStoragePath ?? this.imageStoragePath,
      imageUrl: imageUrl ?? this.imageUrl,
      imageUpdatedAt: imageUpdatedAt ?? this.imageUpdatedAt,
      nearestExpiryDate: nearestExpiryDate ?? this.nearestExpiryDate,
      expiryStatus: expiryStatus ?? this.expiryStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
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
