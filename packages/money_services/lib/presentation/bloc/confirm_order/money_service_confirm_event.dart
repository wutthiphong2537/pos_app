import 'package:equatable/equatable.dart';

import '../../../domain/entities/money_service_type.dart';

sealed class MoneyServiceConfirmEvent extends Equatable {
  const MoneyServiceConfirmEvent();

  @override
  List<Object?> get props => [];
}

final class MoneyServiceOrderSubmitted extends MoneyServiceConfirmEvent {
  const MoneyServiceOrderSubmitted({
    required this.type,
    required this.principalSatang,
    required this.feeDiscountSatang,
    required this.phone,
    required this.carrierId,
    required this.bankName,
    required this.bankAccountNumber,
    required this.note,
    required this.cashierUid,
    required this.cashierName,
  });

  final MoneyServiceType type;
  final int principalSatang;
  final int feeDiscountSatang;
  final String? phone;
  final String? carrierId;
  final String? bankName;
  final String? bankAccountNumber;
  final String note;
  final String cashierUid;
  final String cashierName;

  @override
  List<Object?> get props => [
        type,
        principalSatang,
        feeDiscountSatang,
        phone,
        carrierId,
        bankName,
        bankAccountNumber,
        note,
        cashierUid,
        cashierName,
      ];
}

final class MoneyServiceConfirmReset extends MoneyServiceConfirmEvent {
  const MoneyServiceConfirmReset();
}