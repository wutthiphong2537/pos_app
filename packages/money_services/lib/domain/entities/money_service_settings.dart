import 'money_service_carrier.dart';
import 'money_service_fee_rule.dart';
import 'money_service_type.dart';

class MoneyServiceSettings {
  const MoneyServiceSettings({
    required this.services,
    required this.carriers,
    this.updatedAt,
  });

  final List<MoneyServiceFeeRule> services;
  final List<MoneyServiceCarrier> carriers;
  final DateTime? updatedAt;

  static MoneyServiceSettings get defaults => MoneyServiceSettings(
        services: MoneyServiceFeeRule.defaultRules(),
        carriers: MoneyServiceCarrier.defaults,
        updatedAt: null,
      );

  List<MoneyServiceFeeRule> get enabledServices =>
      services.where((service) => service.enabled).toList(growable: false);

  List<MoneyServiceCarrier> get enabledCarriers => carriers
      .where((carrier) => carrier.enabled)
      .toList(growable: false)
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  MoneyServiceFeeRule ruleForType(MoneyServiceType type) {
    return services.firstWhere(
      (rule) => rule.type == type,
      orElse: () => MoneyServiceFeeRule.defaultRules()
          .firstWhere((rule) => rule.type == type),
    );
  }
}