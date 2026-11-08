// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_location_assignment_dao.dart';

// ignore_for_file: type=lint
mixin _$ProductLocationAssignmentDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $StorageLocationsTable get storageLocations =>
      attachedDatabase.storageLocations;
  $ProductsTable get products => attachedDatabase.products;
  $ProductLocationAssignmentsTable get productLocationAssignments =>
      attachedDatabase.productLocationAssignments;
  ProductLocationAssignmentDaoManager get managers =>
      ProductLocationAssignmentDaoManager(this);
}

class ProductLocationAssignmentDaoManager {
  final _$ProductLocationAssignmentDaoMixin _db;
  ProductLocationAssignmentDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$StorageLocationsTableTableManager get storageLocations =>
      $$StorageLocationsTableTableManager(
        _db.attachedDatabase,
        _db.storageLocations,
      );
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db.attachedDatabase, _db.products);
  $$ProductLocationAssignmentsTableTableManager
  get productLocationAssignments =>
      $$ProductLocationAssignmentsTableTableManager(
        _db.attachedDatabase,
        _db.productLocationAssignments,
      );
}
