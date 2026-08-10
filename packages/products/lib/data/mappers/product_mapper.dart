import 'package:app_database/app_database.dart' as db;

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';

extension CategoryRowMapper on db.Category {
  CategoryEntity toEntity({int productCount = 0}) => CategoryEntity(
        id: id,
        name: name,
        createdAt: createdAt,
        updatedAt: updatedAt,
        productCount: productCount,
      );
}

extension ProductRowMapper on db.Product {
  ProductEntity toEntity({String? categoryName}) => ProductEntity(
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
        imageLocalPath: imageLocalPath,
        imageStoragePath: imageStoragePath,
        imageUrl: imageUrl,
        imageUpdatedAt: imageUpdatedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

ProductEntity mapProductRow(
  db.Product row, {
  Map<String, db.Category>? categoriesById,
}) {
  final categoryName = row.categoryId == null
      ? null
      : categoriesById?[row.categoryId]?.name;
  return row.toEntity(categoryName: categoryName);
}
