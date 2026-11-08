import 'package:equatable/equatable.dart';
import 'package:products/products.dart';

class InventoryProductEntity extends Equatable {
  const InventoryProductEntity({
    required this.id,
    required this.name,
    required this.barcode,
    required this.stock,
    required this.minStock,
    required this.tracksExpiry,
    this.categoryName,
    this.nearestExpiryDate,
    this.expiryStatus = ProductExpiryStatus.none,
    this.primaryLocationCode,
    this.primaryLocationName,
  });

  final String id;
  final String name;
  final String? barcode;
  final int stock;
  final int minStock;
  final bool tracksExpiry;
  final String? categoryName;
  final DateTime? nearestExpiryDate;
  final ProductExpiryStatus expiryStatus;
  final String? primaryLocationCode;
  final String? primaryLocationName;

  bool get isLowStock => stock <= minStock;

  bool get hasExpiryWarning =>
      tracksExpiry &&
      (expiryStatus == ProductExpiryStatus.nearExpiry ||
          expiryStatus == ProductExpiryStatus.expired);

  @override
  List<Object?> get props => [
        id,
        name,
        barcode,
        stock,
        minStock,
        tracksExpiry,
        categoryName,
        nearestExpiryDate,
        expiryStatus,
        primaryLocationCode,
        primaryLocationName,
      ];
}
