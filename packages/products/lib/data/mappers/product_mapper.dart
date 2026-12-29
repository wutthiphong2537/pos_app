import 'package:app_database/app_database.dart' as db;

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';

extension CategoryRowMapper on db.Category {
  CategoryEntity toEntity({int productCount = 0}) => CategoryEntity(
        id: id,
        name: name,
        sortOrder: sortOrder,
        createdAt: createdAt,
        updatedAt: updatedAt,
        productCount: productCount,
      );
}

extension ProductRowMapper on db.Product {
  ProductEntity toEntity({
    String? categoryName,
    DateTime? nearestExpiryDate,
    ProductExpiryStatus expiryStatus = ProductExpiryStatus.none,
    List<String> allowedLocationIds = const [],
  }) =>
      ProductEntity(
        id: id,
        barcode: barcode,
        sku: sku,
        name: name,
        categoryId: categoryId,
        categoryName: categoryName,
        unit: unit,
        price: price,
        cost: cost,
        stock: stock,
        isActive: isActive,
        isQuickKey: isQuickKey,
        isVatable: isVatable,
        earnsPoints: earnsPoints,
        tracksExpiry: tracksExpiry,
        expiryAlertDays: expiryAlertDays,
        defaultShelfLifeDays: defaultShelfLifeDays,
        primaryLocationId: primaryLocationId,
        allowedLocationIds: allowedLocationIds,
        imageLocalPath: imageLocalPath,
        imageStoragePath: imageStoragePath,
        imageUrl: imageUrl,
        imageUpdatedAt: imageUpdatedAt,
        nearestExpiryDate: nearestExpiryDate,
        expiryStatus: expiryStatus,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

ProductEntity mapProductRow(
  db.Product row, {
  Map<String, db.Category>? categoriesById,
  DateTime? nearestExpiryDate,
  ProductExpiryStatus expiryStatus = ProductExpiryStatus.none,
  List<String> allowedLocationIds = const [],
}) {
  final categoryName = row.categoryId == null
      ? null
      : categoriesById?[row.categoryId]?.name;
  return row.toEntity(
    categoryName: categoryName,
    nearestExpiryDate: nearestExpiryDate,
    expiryStatus: expiryStatus,
    allowedLocationIds: allowedLocationIds,
  );
}
