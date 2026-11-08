abstract final class InventoryRoutes {
  static const list = '/inventory';
  static const products = '/inventory/products';
  static const storageLocations = '/inventory/locations';
  static const locationCount = '/inventory/count';
  static const stockAlerts = '/inventory/alerts';

  static String locationCountSession(String locationId) =>
      '/inventory/count/$locationId';

  static String locationProducts(String locationId) =>
      '/inventory/locations/$locationId/products';
}

abstract final class InventoryRouteNames {
  static const hub = 'inventory.hub';
  static const products = 'inventory.products';
  static const storageLocations = 'inventory.storage_locations';
  static const locationProducts = 'inventory.location_products';
  static const locationCount = 'inventory.location_count';
  static const locationCountSession = 'inventory.location_count_session';
  static const stockAlerts = 'inventory.stock_alerts';
}

abstract final class InventoryRouteParams {
  static const locationId = 'locationId';
}
