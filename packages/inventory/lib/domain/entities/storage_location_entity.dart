import 'package:equatable/equatable.dart';

class StorageLocationEntity extends Equatable {
  const StorageLocationEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.sortOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.zone,
    this.stockRowCount = 0,
  });

  final String id;
  final String code;
  final String name;
  final String? zone;
  final int sortOrder;
  final bool isActive;
  final int stockRowCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayLabel => zone == null ? '$code — $name' : '$code — $name ($zone)';

  @override
  List<Object?> get props => [
        id,
        code,
        name,
        zone,
        sortOrder,
        isActive,
        stockRowCount,
        createdAt,
        updatedAt,
      ];
}
