import 'money_service_type.dart';

enum MoneyServiceFeeType { fixed, percent, tiered }

class MoneyServiceFeeTier {
  const MoneyServiceFeeTier({
    required this.upToPrincipalSatang,
    required this.feeSatang,
    this.perPrincipalSatang,
  });

  /// Inclusive upper bound of principal (satang). `null` = open-ended last tier.
  final int? upToPrincipalSatang;
  final int feeSatang;

  /// When set on an open-ended tier: fee = ceil(principal / per) * feeSatang.
  final int? perPrincipalSatang;
}

class MoneyServiceFeeRule {
  const MoneyServiceFeeRule({
    required this.type,
    required this.enabled,
    required this.label,
    required this.feeType,
    required this.feeSatang,
    required this.feePercent,
    required this.minFeeSatang,
    this.maxFeeSatang,
    this.tiers = const [],
  });

  final MoneyServiceType type;
  final bool enabled;
  final String label;
  final MoneyServiceFeeType feeType;
  final int feeSatang;
  final double feePercent;
  final int minFeeSatang;
  final int? maxFeeSatang;
  final List<MoneyServiceFeeTier> tiers;

  /// ป้ายร้าน: 20–50→3, 51–200→5, 201–500→10
  static List<MoneyServiceFeeTier> get defaultTopupTiers => const [
        MoneyServiceFeeTier(upToPrincipalSatang: 5000, feeSatang: 300),
        MoneyServiceFeeTier(upToPrincipalSatang: 20000, feeSatang: 500),
        MoneyServiceFeeTier(upToPrincipalSatang: 50000, feeSatang: 1000),
        MoneyServiceFeeTier(upToPrincipalSatang: null, feeSatang: 1000),
      ];

  /// ป้ายร้าน: 1–1k→15 … 5k–10k→50; เกิน 10k → หมื่นละ 50
  static List<MoneyServiceFeeTier> get defaultCashMoveTiers => const [
        MoneyServiceFeeTier(upToPrincipalSatang: 100000, feeSatang: 1500),
        MoneyServiceFeeTier(upToPrincipalSatang: 300000, feeSatang: 2000),
        MoneyServiceFeeTier(upToPrincipalSatang: 500000, feeSatang: 3000),
        MoneyServiceFeeTier(upToPrincipalSatang: 1000000, feeSatang: 5000),
        MoneyServiceFeeTier(
          upToPrincipalSatang: null,
          feeSatang: 5000,
          perPrincipalSatang: 1000000,
        ),
      ];

  static MoneyServiceFeeRule defaultForType(MoneyServiceType type) {
    switch (type) {
      case MoneyServiceType.topup:
        return MoneyServiceFeeRule(
          type: type,
          enabled: true,
          label: type.label,
          feeType: MoneyServiceFeeType.tiered,
          feeSatang: 300,
          feePercent: 0,
          minFeeSatang: 0,
          tiers: defaultTopupTiers,
        );
      case MoneyServiceType.billpay:
        return MoneyServiceFeeRule(
          type: type,
          enabled: true,
          label: type.label,
          feeType: MoneyServiceFeeType.fixed,
          feeSatang: 1500,
          feePercent: 0,
          minFeeSatang: 0,
        );
      case MoneyServiceType.transfer:
      case MoneyServiceType.deposit:
      case MoneyServiceType.withdraw:
        return MoneyServiceFeeRule(
          type: type,
          enabled: true,
          label: type.label,
          feeType: MoneyServiceFeeType.tiered,
          feeSatang: 1500,
          feePercent: 0,
          minFeeSatang: 0,
          tiers: defaultCashMoveTiers,
        );
    }
  }

  static List<MoneyServiceFeeRule> defaultRules() => MoneyServiceType
      .displayOrder
      .map(defaultForType)
      .toList(growable: false);
}
