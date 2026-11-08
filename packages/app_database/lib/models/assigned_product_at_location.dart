class AssignedProductAtLocation {
  const AssignedProductAtLocation({
    required this.productId,
    required this.name,
    required this.barcode,
    required this.sku,
    required this.isPrimary,
  });

  final String productId;
  final String name;
  final String? barcode;
  final String? sku;
  final bool isPrimary;
}
