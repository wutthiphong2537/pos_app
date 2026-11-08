import 'package:equatable/equatable.dart';

class LocationAssignedProductEntity extends Equatable {
  const LocationAssignedProductEntity({
    required this.productId,
    required this.name,
    required this.isPrimary,
    this.barcode,
    this.sku,
  });

  final String productId;
  final String name;
  final String? barcode;
  final String? sku;
  final bool isPrimary;

  String? get identifierLabel {
    if (barcode != null && barcode!.isNotEmpty) {
      return barcode;
    }
    if (sku != null && sku!.isNotEmpty) {
      return sku;
    }
    return null;
  }

  @override
  List<Object?> get props => [productId, name, barcode, sku, isPrimary];
}
