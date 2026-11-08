class ProductImportRow {
  const ProductImportRow({
    required this.rowNumber,
    this.barcode,
    this.sku,
    this.name,
    this.category,
    this.unit,
    this.price,
    this.cost,
    this.stock,
    this.isActive,
    this.tracksExpiry,
    this.expiryAlertDays,
    this.defaultShelfLifeDays,
  });

  final int rowNumber;
  final String? barcode;
  final String? sku;
  final String? name;
  final String? category;
  final String? unit;
  final double? price;
  final double? cost;
  final int? stock;
  final bool? isActive;
  final bool? tracksExpiry;
  final int? expiryAlertDays;
  final int? defaultShelfLifeDays;

  bool get isEmpty =>
      (name == null || name!.trim().isEmpty) &&
      (barcode == null || barcode!.trim().isEmpty) &&
      (sku == null || sku!.trim().isEmpty);
}
