class CartCustomerEntity {
  const CartCustomerEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.phone,
    required this.pointsBalance,
  });

  final String id;
  final String code;
  final String name;
  final String phone;
  final int pointsBalance;
}
