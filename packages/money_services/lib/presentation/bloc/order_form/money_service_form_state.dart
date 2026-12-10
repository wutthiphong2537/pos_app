import 'package:equatable/equatable.dart';

import '../../../domain/entities/money_service_carrier.dart';
import '../../../domain/entities/money_service_fee_rule.dart';
import '../../../domain/entities/money_service_settings.dart';
import '../../../domain/entities/money_service_type.dart';
import '../../../domain/money_service_fee_calculator.dart';

sealed class MoneyServiceFormState extends Equatable {
  const MoneyServiceFormState();

  @override
  List<Object?> get props => [];
}

final class MoneyServiceFormLoading extends MoneyServiceFormState {
  const MoneyServiceFormLoading();
}

final class MoneyServiceFormFailure extends MoneyServiceFormState {
  const MoneyServiceFormFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class MoneyServiceFormReady extends MoneyServiceFormState {
  const MoneyServiceFormReady({
    required this.settings,
    required this.selectedType,
    required this.principalInput,
    required this.feeDiscountInput,
    required this.phone,
    required this.carrierId,
    required this.bankName,
    required this.bankAccountNumber,
    required this.note,
  });

  final MoneyServiceSettings settings;
  final MoneyServiceType selectedType;
  final String principalInput;
  final String feeDiscountInput;
  final String phone;
  final String? carrierId;
  final String bankName;
  final String bankAccountNumber;
  final String note;

  MoneyServiceFeeRule get activeRule => settings.ruleForType(selectedType);

  int get principalSatang => parsePrincipalBahtToSatang(principalInput);

  int get baseFeeSatang =>
      calculateMoneyServiceFeeSatang(principalSatang, activeRule);

  int get feeDiscountSatang {
    final requested = parsePrincipalBahtToSatang(feeDiscountInput);
    return requested.clamp(0, baseFeeSatang);
  }

  int get feeSatang => applyMoneyServiceFeeDiscount(
        baseFeeSatang: baseFeeSatang,
        discountSatang: feeDiscountSatang,
      );

  int get totalSatang => principalSatang + feeSatang;

  /// All service types in display order (tabs) — not only enabled.
  List<MoneyServiceFeeRule> get selectableServices => [
        for (final type in MoneyServiceType.displayOrder)
          settings.ruleForType(type),
      ];

  List<MoneyServiceCarrier> get selectableCarriers =>
      settings.enabledCarriers;

  bool get canSubmit {
    if (!activeRule.enabled || principalSatang <= 0) return false;
    if (selectedType == MoneyServiceType.topup) {
      if (phone.trim().isEmpty) return false;
      if (carrierId == null || carrierId!.isEmpty) return false;
    }
    if (selectedType == MoneyServiceType.transfer) {
      if (bankName.trim().isEmpty) return false;
      if (bankAccountNumber.trim().isEmpty) return false;
    }
    return true;
  }

  MoneyServiceFormReady copyWith({
    MoneyServiceSettings? settings,
    MoneyServiceType? selectedType,
    String? principalInput,
    String? feeDiscountInput,
    String? phone,
    String? carrierId,
    bool clearCarrier = false,
    String? bankName,
    String? bankAccountNumber,
    String? note,
  }) {
    return MoneyServiceFormReady(
      settings: settings ?? this.settings,
      selectedType: selectedType ?? this.selectedType,
      principalInput: principalInput ?? this.principalInput,
      feeDiscountInput: feeDiscountInput ?? this.feeDiscountInput,
      phone: phone ?? this.phone,
      carrierId: clearCarrier ? null : carrierId ?? this.carrierId,
      bankName: bankName ?? this.bankName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      note: note ?? this.note,
    );
  }

  @override
  List<Object?> get props => [
        settings,
        selectedType,
        principalInput,
        feeDiscountInput,
        phone,
        carrierId,
        bankName,
        bankAccountNumber,
        note,
      ];
}
