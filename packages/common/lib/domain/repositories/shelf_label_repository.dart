import '../entities/shelf_label_layout.dart';

/// Local cache of the web-owned shelf label designs.
abstract interface class ShelfLabelRepository {
  Future<ShelfLabelSettings> getSettings();

  Future<void> applyRemote(ShelfLabelSettings settings);
}
