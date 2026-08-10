import 'package:app_config/app_config.dart';

class FirestorePaths {
  const FirestorePaths(this._storeId);

  final String _storeId;

  String get storeDoc => 'stores/$_storeId';

  String productsCollection() => '$storeDoc/products';

  String productDoc(String productId) => '${productsCollection()}/$productId';

  String categoriesCollection() => '$storeDoc/categories';

  String categoryDoc(String categoryId) => '${categoriesCollection()}/$categoryId';

  String salesCollection() => '$storeDoc/sales';

  String saleDoc(String saleId) => '${salesCollection()}/$saleId';

  String productImageStoragePath(String productId, String extension) =>
      'stores/$_storeId/products/$productId/image$extension';
}

FirestorePaths firestorePaths(AppConfig config) =>
    FirestorePaths(config.storeId);
