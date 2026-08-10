import 'package:go_router/go_router.dart';

import '../../presentation/pages/categories_page.dart';
import '../../presentation/pages/product_form_page.dart';
import '../../presentation/pages/products_page.dart';
import 'products_routes.dart';

class ProductsRouteConfig {
  const ProductsRouteConfig();

  List<RouteBase> get routes => [
        GoRoute(
          path: ProductsRoutes.list,
          name: ProductsRouteNames.list,
          builder: (context, state) => const ProductsPage(),
          routes: [
            GoRoute(
              path: 'categories',
              name: ProductsRouteNames.categories,
              builder: (context, state) => const CategoriesPage(),
            ),
            GoRoute(
              path: 'new',
              name: ProductsRouteNames.create,
              builder: (context, state) => const ProductFormPage(),
            ),
            GoRoute(
              path: ':${ProductsRouteParams.id}/edit',
              name: ProductsRouteNames.edit,
              builder: (context, state) {
                final id = state.pathParameters[ProductsRouteParams.id]!;
                return ProductFormPage(productId: id);
              },
            ),
          ],
        ),
      ];
}
