import 'package:injectable/injectable.dart';

import '../entities/stock_alerts_snapshot.dart';
import '../repositories/inventory_repository.dart';

@injectable
class WatchStockAlertsUseCase {
  WatchStockAlertsUseCase(this._repository);

  final InventoryRepository _repository;

  Stream<StockAlertsSnapshot> call() =>
      _repository.watchProducts().map(StockAlertsSnapshot.fromProducts);
}
