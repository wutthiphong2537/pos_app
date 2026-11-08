import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category/category_local_datasource.dart';

@LazySingleton(as: CategoryRepository)
class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._localDataSource);

  final CategoryLocalDataSource _localDataSource;

  @override
  Stream<List<CategoryEntity>> watchCategories() =>
      _localDataSource.watchCategories();

  @override
  Future<List<CategoryEntity>> getCategories() => _localDataSource.getCategories();

  @override
  Future<CategoryEntity?> getCategoryById(String id) =>
      _localDataSource.getCategoryById(id);

  @override
  Future<void> saveCategory(CategoryEntity category) async {
    final name = category.name.trim();
    if (name.isEmpty) {
      throw const UnknownException(message: 'กรุณาระบุชื่อหมวดหมู่');
    }

    final duplicate = await _localDataSource.findByNameIgnoreCase(name);
    if (duplicate != null && duplicate.id != category.id) {
      throw const UnknownException(message: 'ชื่อหมวดหมู่นี้มีในระบบแล้ว');
    }

    final now = DateTime.now();
    final existing = await _localDataSource.getCategoryById(category.id);
    final normalized = CategoryEntity(
      id: category.id,
      name: name,
      sortOrder: existing?.sortOrder ?? category.sortOrder,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      productCount: existing?.productCount ?? 0,
    );

    if (existing == null) {
      await _localDataSource.insertCategory(normalized);
      return;
    }

    await _localDataSource.updateCategory(normalized);
  }

  @override
  Future<void> deleteCategory(String id) async {
    final existing = await _localDataSource.getCategoryById(id);
    if (existing == null) {
      return;
    }

    if (existing.productCount > 0) {
      throw UnknownException(
        message:
            'ไม่สามารถลบได้ — มีสินค้า ${existing.productCount} รายการในหมวดนี้',
      );
    }

    await _localDataSource.deleteCategory(id);
  }

  @override
  Future<void> moveCategory(String categoryId, {required bool up}) =>
      _localDataSource.moveCategory(categoryId, up: up);
}
