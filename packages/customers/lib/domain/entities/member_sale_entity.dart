class MemberSaleItemEntity {
  const MemberSaleItemEntity({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  final String productName;
  final int quantity;
  final double unitPrice;
  final double subtotal;
}

class MemberSaleEntity {
  const MemberSaleEntity({
    required this.id,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.paymentMethod,
    required this.items,
    this.receiptNo,
    this.subtotalAmount = 0,
    this.promoDiscount = 0,
    this.couponDiscount = 0,
    this.manualDiscount = 0,
    this.pointsDiscount = 0,
    this.pointsEarned = 0,
    this.pointsRedeemed = 0,
    this.couponCode,
    this.couponName,
  });

  final String id;
  final String? receiptNo;
  final double totalAmount;
  final double subtotalAmount;
  final double promoDiscount;
  final double couponDiscount;
  final double manualDiscount;
  final double pointsDiscount;
  final int pointsEarned;
  final int pointsRedeemed;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final String? couponCode;
  final String? couponName;
  final List<MemberSaleItemEntity> items;

  bool get isCompleted => status == 'completed';

  String get billLabel {
    final receipt = receiptNo?.trim() ?? '';
    if (receipt.isNotEmpty) return receipt;
    return id.length <= 8 ? id : id.substring(0, 8);
  }
}

class MemberPurchaseSummary {
  const MemberPurchaseSummary({
    required this.paidCount,
    required this.voidedCount,
    required this.spentAmount,
    required this.lastPaidAt,
    required this.couponBillCount,
    required this.promoBillCount,
    required this.pointsRedeemedAmount,
  });

  final int paidCount;
  final int voidedCount;
  final double spentAmount;
  final DateTime? lastPaidAt;
  final int couponBillCount;
  final int promoBillCount;
  final double pointsRedeemedAmount;
}

MemberPurchaseSummary summarizeMemberPurchases(List<MemberSaleEntity> sales) {
  var paidCount = 0;
  var voidedCount = 0;
  var spentAmount = 0.0;
  DateTime? lastPaidAt;
  var couponBillCount = 0;
  var promoBillCount = 0;
  var pointsRedeemedAmount = 0.0;

  for (final sale in sales) {
    if (!sale.isCompleted) {
      voidedCount += 1;
      continue;
    }
    paidCount += 1;
    spentAmount += sale.totalAmount;
    if (lastPaidAt == null || sale.createdAt.isAfter(lastPaidAt)) {
      lastPaidAt = sale.createdAt;
    }
    if (sale.couponDiscount > 0) couponBillCount += 1;
    if (sale.promoDiscount > 0) promoBillCount += 1;
    pointsRedeemedAmount += sale.pointsDiscount;
  }

  return MemberPurchaseSummary(
    paidCount: paidCount,
    voidedCount: voidedCount,
    spentAmount: spentAmount,
    lastPaidAt: lastPaidAt,
    couponBillCount: couponBillCount,
    promoBillCount: promoBillCount,
    pointsRedeemedAmount: pointsRedeemedAmount,
  );
}
