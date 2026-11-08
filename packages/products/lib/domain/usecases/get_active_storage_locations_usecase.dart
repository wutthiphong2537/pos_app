import 'package:app_database/app_database.dart';
import 'package:injectable/injectable.dart';

import '../entities/product_form_location_option.dart';

@injectable
class GetActiveStorageLocationsUseCase {
  GetActiveStorageLocationsUseCase(this._storageLocationDao);

  final StorageLocationDao _storageLocationDao;

  Future<List<ProductFormLocationOption>> call() async {
    final rows = await _storageLocationDao.getAllActive();
    return rows
        .map(
          (row) => ProductFormLocationOption(
            id: row.id,
            code: row.code,
            name: row.name,
            zone: row.zone,
          ),
        )
        .toList();
  }
}
