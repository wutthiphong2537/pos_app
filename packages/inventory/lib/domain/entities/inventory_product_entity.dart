import 'package:equatable/equatable.dart';

class InventoryProductEntity extends Equatable {
  const InventoryProductEntity({
    required this.id,
    required this.name,
    required this.barcode,
    required this.stock,
    required this.minStock,
    this.categoryName,
  });

  final String id;
  final String name;
  final String? barcode;
  final int stock;
  final int minStock;
  final String? categoryName;

  bool get isLowStock => stock <= minStock;

  @override
  List<Object?> get props => [id, name, barcode, stock, minStock, categoryName];
}
