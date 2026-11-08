import '../entities/category_entity.dart';

abstract interface class CategoryRepository {
  Stream<List<CategoryEntity>> watchCategories();

  Future<List<CategoryEntity>> getCategories();

  Future<CategoryEntity?> getCategoryById(String id);

  Future<void> saveCategory(CategoryEntity category);

  Future<void> deleteCategory(String id);

  Future<void> moveCategory(String categoryId, {required bool up});
}
