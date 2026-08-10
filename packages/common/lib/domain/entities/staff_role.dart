enum StaffRole {
  cashier,
  manager;

  static StaffRole fromString(String value) => switch (value) {
        'manager' => StaffRole.manager,
        _ => StaffRole.cashier,
      };

  String get value => switch (this) {
        StaffRole.manager => 'manager',
        StaffRole.cashier => 'cashier',
      };
}

abstract final class StaffPermissions {
  static bool isManager(StaffRole role) => role == StaffRole.manager;

  static bool canManageProducts(StaffRole role) => isManager(role);

  static bool canImportExport(StaffRole role) => isManager(role);

  static bool canManageCategories(StaffRole role) => isManager(role);

  static bool canVoidSale(StaffRole role) => isManager(role);

  static bool canManageInventory(StaffRole role) => isManager(role);

  static bool canViewReports(StaffRole role) => true;
}
