class LocationStockProduct {
  const LocationStockProduct({
    required this.productId,
    required this.name,
    required this.barcode,
    required this.expectedQty,
    required this.tracksExpiry,
  });

  final String productId;
  final String name;
  final String? barcode;
  final int expectedQty;
  final bool tracksExpiry;
}
