import 'package:common/common.dart';
import 'package:equatable/equatable.dart';

class StaffSession extends Equatable {
  const StaffSession({
    required this.staffId,
    required this.name,
    required this.role,
  });

  final String staffId;
  final String name;
  final StaffRole role;

  bool get isManager => StaffPermissions.isManager(role);

  Map<String, dynamic> toJson() => {
        'staffId': staffId,
        'name': name,
        'role': role.value,
      };

  factory StaffSession.fromJson(Map<String, dynamic> json) {
    return StaffSession(
      staffId: json['staffId'] as String,
      name: json['name'] as String,
      role: StaffRole.fromString(json['role'] as String),
    );
  }

  @override
  List<Object?> get props => [staffId, name, role];
}
