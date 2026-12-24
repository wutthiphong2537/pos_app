import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../models/location_stock_product.dart';
import '../tables/product_batches.dart';
import '../tables/product_stock_by_location.dart';
import '../tables/products.dart';

part 'location_count_dao.g.dart';

@DriftAccessor(tables: [Products, ProductStockByLocation, ProductBatches])
class LocationCountDao extends DatabaseAccessor<AppDatabase>
    with _$LocationCountDaoMixin {
  LocationCountDao(super.db);

  Future<List<LocationStockProduct>> getProductsAtLocation(
    String locationId,
  ) async {
    final byProductId = <String, LocationStockProduct>{};

    final locationStockRows =
        await (select(productStockByLocation).join([
                innerJoin(
                  products,
                  products.id.equalsExp(productStockByLocation.productId),
                ),
              ])
              ..where(
                productStockByLocation.locationId.equals(locationId) &
                    productStockByLocation.quantity.isBiggerThanValue(0) &
                    products.tracksExpiry.equals(false),
              )
              ..orderBy([OrderingTerm.asc(products.name)]))
            .get();

    for (final row in locationStockRows) {
      final product = row.readTable(products);
      byProductId[product.id] = LocationStockProduct(
        productId: product.id,
        name: product.name,
        barcode: product.barcode,
        expectedQty: row.readTable(productStockByLocation).quantity,
        tracksExpiry: false,
      );
    }

    final batchRows =
        await (select(productBatches).join([
              innerJoin(
                products,
                products.id.equalsExp(productBatches.productId),
              ),
            ])..where(
              productBatches.locationId.equals(locationId) &
                  productBatches.quantity.isBiggerThanValue(0) &
                  products.tracksExpiry.equals(true),
            ))
            .get();

    final batchQtyByProduct = <String, int>{};
    final productById = <String, Product>{};
    for (final row in batchRows) {
      final product = row.readTable(products);
      final batch = row.readTable(productBatches);
      productById[product.id] = product;
      batchQtyByProduct[product.id] =
          (batchQtyByProduct[product.id] ?? 0) + batch.quantity;
    }

    for (final entry in batchQtyByProduct.entries) {
      final productRow = productById[entry.key]!;
      byProductId[entry.key] = LocationStockProduct(
        productId: entry.key,
        name: productRow.name,
        barcode: productRow.barcode,
        expectedQty: entry.value,
        tracksExpiry: true,
      );
    }

    final results = byProductId.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return results;
  }
}
