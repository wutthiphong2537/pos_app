import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/categories.dart';
import '../tables/products.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories, Products])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Future<List<Category>> getAll() => (select(categories)
        ..orderBy([
          (row) => OrderingTerm.asc(row.sortOrder),
          (row) => OrderingTerm.asc(row.name),
        ]))
      .get();

  Stream<List<Category>> watchAll() => (select(categories)
        ..orderBy([
          (row) => OrderingTerm.asc(row.sortOrder),
          (row) => OrderingTerm.asc(row.name),
        ]))
      .watch();

  Future<Category?> findById(String id) =>
      (select(categories)..where((row) => row.id.equals(id)))
          .getSingleOrNull();

  Future<Category?> findByName(String name) =>
      (select(categories)..where((row) => row.name.equals(name)))
          .getSingleOrNull();

  Future<Category?> findByNameIgnoreCase(String name) {
    final normalized = name.trim().toLowerCase();
    return (select(categories)
          ..where((row) => row.name.lower().equals(normalized)))
        .getSingleOrNull();
  }

  Future<int> countProducts(String categoryId) async {
    final query = selectOnly(products)
      ..addColumns([products.id.count()])
      ..where(products.categoryId.equals(categoryId));
    final row = await query.getSingle();
    return row.read(products.id.count()) ?? 0;
  }

  Future<int> insertCategory(CategoriesCompanion category) =>
      into(categories).insert(category);

  Future<bool> updateCategory(Category category) =>
      update(categories).replace(category);

  Future<int> deleteCategory(String id) =>
      (delete(categories)..where((row) => row.id.equals(id))).go();

  Future<int> maxSortOrder() async {
    final query = selectOnly(categories)
      ..addColumns([categories.sortOrder.max()]);
    final row = await query.getSingle();
    return row.read(categories.sortOrder.max()) ?? -1;
  }

  Future<void> updateSortOrder(String id, int sortOrder) async {
    await (update(categories)..where((row) => row.id.equals(id))).write(
      CategoriesCompanion(
        sortOrder: Value(sortOrder),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
