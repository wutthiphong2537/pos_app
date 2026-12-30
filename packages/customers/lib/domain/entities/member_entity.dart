class MemberEntity {
  const MemberEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.phone,
    required this.pointsBalance,
    required this.isActive,
    required this.customerGroup,
    required this.createdAt,
    required this.updatedAt,
    this.email,
    this.note = '',
  });

  final String id;
  final String code;
  final String name;
  final String phone;
  final String? email;
  final String note;
  final bool isActive;
  final int pointsBalance;
  final String customerGroup;
  final DateTime createdAt;
  final DateTime updatedAt;
}
