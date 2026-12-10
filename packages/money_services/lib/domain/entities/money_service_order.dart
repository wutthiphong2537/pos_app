import 'money_service_type.dart';

class MoneyServiceOrder {
  const MoneyServiceOrder({
    required this.id,
    required this.orderNo,
    required this.orderSeq,
    required this.type,
    required this.principalSatang,
    required this.feeSatang,
    this.feeDiscountSatang = 0,
    required this.totalSatang,
    required this.paymentMethod,
    this.phone,
    this.carrierId,
    this.carrierName,
    this.bankName,
    this.bankAccountNumber,
    required this.note,
    required this.status,
    this.cashierUid,
    required this.cashierName,
    required this.createdAt,
  });

  final String id;
  final String orderNo;
  final int orderSeq;
  final MoneyServiceType type;
  final int principalSatang;

  /// Fee charged after discount.
  final int feeSatang;

  /// Discount applied against the rule-based fee.
  final int feeDiscountSatang;
  final int totalSatang;
  final String paymentMethod;
  final String? phone;
  final String? carrierId;
  final String? carrierName;
  final String? bankName;
  final String? bankAccountNumber;
  final String note;
  final String status;
  final String? cashierUid;
  final String cashierName;
  final DateTime createdAt;

  String get typeLabel => type.label;

  int get baseFeeSatang => feeSatang + feeDiscountSatang;

  double get principalBaht => principalSatang / 100;
  double get feeBaht => feeSatang / 100;
  double get feeDiscountBaht => feeDiscountSatang / 100;
  double get baseFeeBaht => baseFeeSatang / 100;
  double get totalBaht => totalSatang / 100;
}
