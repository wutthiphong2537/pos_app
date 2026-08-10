abstract final class ProductsRoutes {
  static const list = '/products';
  static const create = '/products/new';
  static const edit = '/products/:id/edit';
  static const categories = '/products/categories';
}

abstract final class ProductsRouteNames {
  static const list = 'products.list';
  static const create = 'products.create';
  static const edit = 'products.edit';
  static const categories = 'products.categories';
}

abstract final class ProductsRouteParams {
  static const id = 'id';
}
