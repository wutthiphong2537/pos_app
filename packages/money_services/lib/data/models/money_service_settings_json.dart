import 'dart:convert';

import '../../domain/entities/money_service_carrier.dart';
import '../../domain/entities/money_service_fee_rule.dart';
import '../../domain/entities/money_service_settings.dart';
import '../../domain/entities/money_service_type.dart';
import '../../domain/money_service_fee_calculator.dart';

abstract final class MoneyServiceSettingsJson {
  static MoneyServiceSettings parse(String rawJson, {DateTime? updatedAt}) {
    try {
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      return fromMap(decoded, updatedAt: updatedAt);
    } on Object {
      return MoneyServiceSettings.defaults;
    }
  }

  static MoneyServiceSettings fromFirestoreMap(
    Map<String, dynamic> data, {
    DateTime? updatedAt,
  }) {
    return fromMap(data, updatedAt: updatedAt);
  }

  static MoneyServiceSettings fromMap(
    Map<String, dynamic> data, {
    DateTime? updatedAt,
  }) {
    final serviceDocs = data['services'] as List<dynamic>? ?? const [];
    final byType = <MoneyServiceType, Map<String, dynamic>>{};
    for (final item in serviceDocs) {
      if (item is! Map<String, dynamic>) continue;
      final type = MoneyServiceType.tryParse(item['type'] as String?);
      if (type != null) byType[type] = item;
    }

    final services = MoneyServiceType.displayOrder
        .map((type) => _parseFeeRule(byType[type], type))
        .toList(growable: false);

    final carrierDocs = data['carriers'] as List<dynamic>? ?? const [];
    final carriers = <MoneyServiceCarrier>[];
    for (var i = 0; i < carrierDocs.length; i++) {
      final item = carrierDocs[i];
      if (item is! Map<String, dynamic>) continue;
      final carrier = _parseCarrier(item, i);
      if (carrier != null) carriers.add(carrier);
    }
    carriers.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return MoneyServiceSettings(
      services: services,
      carriers: carriers.isNotEmpty
          ? carriers
          : MoneyServiceCarrier.defaults,
      updatedAt: updatedAt,
    );
  }

  static String encode(MoneyServiceSettings settings) {
    return jsonEncode({
      'services': settings.services
          .map(
            (service) => {
              'type': service.type.name,
              'enabled': service.enabled,
              'label': service.label,
              'feeType': service.feeType.name,
              'feeSatang': service.feeSatang,
              'feePercent': service.feePercent,
              'minFeeSatang': service.minFeeSatang,
              'maxFeeSatang': service.maxFeeSatang,
              'tiers': service.tiers
                  .map(
                    (tier) => {
                      'upToPrincipalSatang': tier.upToPrincipalSatang,
                      'feeSatang': tier.feeSatang,
                      'perPrincipalSatang': tier.perPrincipalSatang,
                    },
                  )
                  .toList(growable: false),
            },
          )
          .toList(growable: false),
      'carriers': settings.carriers
          .map(
            (carrier) => {
              'id': carrier.id,
              'name': carrier.name,
              'enabled': carrier.enabled,
              'sortOrder': carrier.sortOrder,
            },
          )
          .toList(growable: false),
    });
  }

  static MoneyServiceFeeType _parseFeeType(Object? value) {
    switch (value) {
      case 'percent':
        return MoneyServiceFeeType.percent;
      case 'tiered':
        return MoneyServiceFeeType.tiered;
      default:
        return MoneyServiceFeeType.fixed;
    }
  }

  static MoneyServiceFeeRule _parseFeeRule(
    Map<String, dynamic>? doc,
    MoneyServiceType type,
  ) {
    final defaults = MoneyServiceSettings.defaults.ruleForType(type);
    if (doc == null) return defaults;

    final feeType = _parseFeeType(doc['feeType']);
    final label = (doc['label'] as String?)?.trim();
    final tierDocs = doc['tiers'] as List<dynamic>? ?? const [];
    final tiers = <MoneyServiceFeeTier>[];
    for (final item in tierDocs) {
      if (item is! Map<String, dynamic>) continue;
      final feeSatang = _readInt(item['feeSatang'], 0);
      final upTo = _readNullableInt(item['upToPrincipalSatang']);
      final per = _readNullableInt(item['perPrincipalSatang']);
      tiers.add(
        MoneyServiceFeeTier(
          upToPrincipalSatang: upTo,
          feeSatang: feeSatang,
          perPrincipalSatang: upTo == null && per != null && per > 0
              ? per
              : null,
        ),
      );
    }

    return MoneyServiceFeeRule(
      type: type,
      enabled: doc['enabled'] as bool? ?? defaults.enabled,
      label: label != null && label.isNotEmpty ? label : defaults.label,
      feeType: feeType,
      feeSatang: _readInt(doc['feeSatang'], defaults.feeSatang),
      feePercent: _readDouble(doc['feePercent'], defaults.feePercent),
      minFeeSatang: _readInt(doc['minFeeSatang'], 0),
      maxFeeSatang: _readNullableInt(doc['maxFeeSatang']),
      tiers: tiers.isNotEmpty
          ? sortMoneyServiceFeeTiers(tiers)
          : switch (type) {
              MoneyServiceType.topup => MoneyServiceFeeRule.defaultTopupTiers,
              MoneyServiceType.billpay => const <MoneyServiceFeeTier>[],
              MoneyServiceType.transfer ||
              MoneyServiceType.deposit ||
              MoneyServiceType.withdraw =>
                MoneyServiceFeeRule.defaultCashMoveTiers,
            },
    );
  }

  static MoneyServiceCarrier? _parseCarrier(
    Map<String, dynamic> doc,
    int index,
  ) {
    final id = (doc['id'] as String?)?.trim() ?? '';
    final name = (doc['name'] as String?)?.trim() ?? '';
    if (id.isEmpty || name.isEmpty) return null;
    return MoneyServiceCarrier(
      id: id,
      name: name,
      enabled: doc['enabled'] as bool? ?? true,
      sortOrder: _readInt(doc['sortOrder'], index),
    );
  }

  static int _readInt(Object? value, int fallback) {
    if (value is num && value.isFinite) {
      return value.floor().clamp(0, 1 << 30);
    }
    return fallback;
  }

  static int? _readNullableInt(Object? value) {
    if (value is num && value.isFinite) {
      return value.floor().clamp(0, 1 << 30);
    }
    return null;
  }

  static double _readDouble(Object? value, double fallback) {
    if (value is num && value.isFinite) {
      return value.toDouble().clamp(0, 1000000);
    }
    return fallback;
  }
}
