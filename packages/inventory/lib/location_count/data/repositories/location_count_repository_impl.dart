import 'package:app_database/app_database.dart' as db;
import 'package:injectable/injectable.dart';
import 'package:products/domain/usecases/get_product_usecase.dart';

import '../../../domain/entities/stock_adjustment_type.dart';
import '../../../domain/repositories/inventory_repository.dart';
import '../../../domain/repositories/storage_location_repository.dart';
import '../../domain/entities/location_count_item_entity.dart';
import '../../domain/entities/location_count_session_entity.dart';
import '../../domain/repositories/location_count_repository.dart';

@LazySingleton(as: LocationCountRepository)
class LocationCountRepositoryImpl implements LocationCountRepository {
  LocationCountRepositoryImpl(
    this._locationCountDao,
    this._storageLocationRepository,
    this._inventoryRepository,
    this._getProductUseCase,
  );

  final db.LocationCountDao _locationCountDao;
  final StorageLocationRepository _storageLocationRepository;
  final InventoryRepository _inventoryRepository;
  final GetProductUseCase _getProductUseCase;

  @override
  Future<LocationCountSessionEntity?> loadSession(String locationId) async {
    final location =
        await _storageLocationRepository.getLocationById(locationId);
    if (location == null) {
      return null;
    }

    final rows = await _locationCountDao.getProductsAtLocation(locationId);
    return LocationCountSessionEntity(
      locationId: location.id,
      locationCode: location.code,
      locationName: location.name,
      zone: location.zone,
      items: rows
          .map(
            (row) => LocationCountItemEntity(
              productId: row.productId,
              name: row.name,
              barcode: row.barcode,
              expectedQty: row.expectedQty,
              countedQty: 0,
              tracksExpiry: row.tracksExpiry,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> submitCount({
    required LocationCountSessionEntity session,
    required String note,
  }) async {
    for (final item in session.items) {
      if (!item.hasDifference) {
        continue;
      }

      DateTime? expiryDate;
      if (item.tracksExpiry && item.countedQty > item.expectedQty) {
        final product = await _getProductUseCase(item.productId);
        final shelfLifeDays = product?.defaultShelfLifeDays ?? 365;
        expiryDate = DateTime.now().add(Duration(days: shelfLifeDays));
      }

      await _inventoryRepository.adjustStock(
        productId: item.productId,
        type: StockAdjustmentType.count,
        value: item.countedQty,
        note: note,
        expiryDate: expiryDate,
        locationId: session.locationId,
      );
    }
  }
}
