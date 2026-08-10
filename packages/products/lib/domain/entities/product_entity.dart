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
    this.imageLocalPath,
    this.imageStoragePath,
    this.imageUrl,
    this.imageUpdatedAt,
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
  final String? imageLocalPath;
  final String? imageStoragePath;
  final String? imageUrl;
  final DateTime? imageUpdatedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasIdentifier =>
      (barcode?.isNotEmpty ?? false) || (sku?.isNotEmpty ?? false);
}
