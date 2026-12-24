class CouponCheckout {
  const CouponCheckout({
    required this.code,
    required this.campaignId,
    required this.name,
    required this.discountBaht,
  });

  final String code;
  final String campaignId;
  final String name;
  final double discountBaht;
}
