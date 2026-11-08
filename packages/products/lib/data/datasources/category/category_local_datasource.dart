import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/category_entity.dart';
import '../../mappers/product_mapper.dart';

abstract interface class CategoryLocalDataSource {
  Stream<List<CategoryEntity>> watchCategories();

  Future<List<CategoryEntity>> getCategories();

  Future<CategoryEntity?> getCategoryById(String id);

  Future<CategoryEntity?> findByNameIgnoreCase(String name);

  Future<void> insertCategory(CategoryEntity category);

  Future<void> updateCategory(CategoryEntity category);

  Future<void> deleteCategory(String id);

  Future<void> moveCategory(String categoryId, {required bool up});

  Future<int> countProducts(String categoryId);
}

@LazySingleton(as: CategoryLocalDataSource)
class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {
  CategoryLocalDataSourceImpl(
    this._categoryDao,
    this._syncOutboxDao,
  );

  final db.CategoryDao _categoryDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final Uuid _uuid = const Uuid();

  @override
  Stream<List<CategoryEntity>> watchCategories() {
    return _categoryDao.watchAll().asyncMap(_mapRows);
  }

  @override
  Future<List<CategoryEntity>> getCategories() async {
    final rows = await _categoryDao.getAll();
    return _mapRows(rows);
  }

  @override
  Future<CategoryEntity?> getCategoryById(String id) async {
    final row = await _categoryDao.findById(id);
    if (row == null) {
      return null;
    }

    final productCount = await _categoryDao.countProducts(id);
    return row.toEntity(productCount: productCount);
  }

  @override
  Future<CategoryEntity?> findByNameIgnoreCase(String name) async {
    final row = await _categoryDao.findByNameIgnoreCase(name);
    if (row == null) {
      return null;
    }

    final productCount = await _categoryDao.countProducts(row.id);
    return row.toEntity(productCount: productCount);
  }

  @override
  Future<void> insertCategory(CategoryEntity category) async {
    final sortOrder = category.sortOrder != 0
        ? category.sortOrder
        : (await _categoryDao.maxSortOrder()) + 1;
    await _categoryDao.insertCategory(
      db.CategoriesCompanion.insert(
        id: category.id,
        name: category.name,
        sortOrder: Value(sortOrder),
        createdAt: category.createdAt,
        updatedAt: category.updatedAt,
      ),
    );
    await _enqueueCategorySync(category.id);
  }

  @override
  Future<void> updateCategory(CategoryEntity category) async {
    final row = await _categoryDao.findById(category.id);
    if (row == null) {
      return;
    }

    await _categoryDao.updateCategory(
      row.copyWith(
        name: category.name,
        sortOrder: category.sortOrder,
        updatedAt: category.updatedAt,
      ),
    );
    await _enqueueCategorySync(category.id);
  }

  @override
  Future<void> moveCategory(String categoryId, {required bool up}) async {
    final categories = await _categoryDao.getAll();
    final index = categories.indexWhere((row) => row.id == categoryId);
    if (index < 0) {
      return;
    }

    final swapIndex = up ? index - 1 : index + 1;
    if (swapIndex < 0 || swapIndex >= categories.length) {
      return;
    }

    final current = categories[index];
    final neighbor = categories[swapIndex];
    await _categoryDao.updateSortOrder(current.id, neighbor.sortOrder);
    await _categoryDao.updateSortOrder(neighbor.id, current.sortOrder);
    await _enqueueCategorySync(current.id);
    await _enqueueCategorySync(neighbor.id);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _categoryDao.deleteCategory(id);
    await _enqueueCategorySync(id);
  }

  @override
  Future<int> countProducts(String categoryId) =>
      _categoryDao.countProducts(categoryId);

  Future<List<CategoryEntity>> _mapRows(List<db.Category> rows) async {
    final entities = <CategoryEntity>[];
    for (final row in rows) {
      final productCount = await _categoryDao.countProducts(row.id);
      entities.add(row.toEntity(productCount: productCount));
    }
    return entities;
  }

  Future<void> _enqueueCategorySync(String categoryId) {
    return _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'category',
      entityId: categoryId,
      payload: jsonEncode({'categoryId': categoryId}),
    );
  }
}
