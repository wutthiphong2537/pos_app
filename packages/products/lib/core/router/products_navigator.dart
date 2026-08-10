import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'products_routes.dart';

extension ProductsNavigator on BuildContext {
  void pushCreateProduct() => pushNamed(ProductsRouteNames.create);

  void pushEditProduct(String id) => pushNamed(
        ProductsRouteNames.edit,
        pathParameters: {ProductsRouteParams.id: id},
      );

  void pushCategories() => pushNamed(ProductsRouteNames.categories);
}
