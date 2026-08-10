import 'package:common/common.dart';
import 'package:equatable/equatable.dart';

class StaffEntity extends Equatable {
  const StaffEntity({
    required this.id,
    required this.name,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String name;
  final StaffRole role;
  final bool isActive;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, role, isActive, createdAt];
}
