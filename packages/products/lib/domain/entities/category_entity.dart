class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.productCount = 0,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int productCount;
}
