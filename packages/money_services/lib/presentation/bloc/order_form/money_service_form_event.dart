import 'package:equatable/equatable.dart';

import '../../../domain/entities/money_service_type.dart';

sealed class MoneyServiceFormEvent extends Equatable {
  const MoneyServiceFormEvent();

  @override
  List<Object?> get props => [];
}

final class MoneyServiceFormStarted extends MoneyServiceFormEvent {
  const MoneyServiceFormStarted();
}

final class MoneyServiceFormSettingsRefreshRequested
    extends MoneyServiceFormEvent {
  const MoneyServiceFormSettingsRefreshRequested();
}

final class MoneyServiceTypeChanged extends MoneyServiceFormEvent {
  const MoneyServiceTypeChanged(this.type);

  final MoneyServiceType type;

  @override
  List<Object?> get props => [type];
}

final class MoneyServicePrincipalChanged extends MoneyServiceFormEvent {
  const MoneyServicePrincipalChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class MoneyServiceFeeDiscountChanged extends MoneyServiceFormEvent {
  const MoneyServiceFeeDiscountChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class MoneyServicePhoneChanged extends MoneyServiceFormEvent {
  const MoneyServicePhoneChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class MoneyServiceCarrierChanged extends MoneyServiceFormEvent {
  const MoneyServiceCarrierChanged(this.carrierId);

  final String? carrierId;

  @override
  List<Object?> get props => [carrierId];
}

final class MoneyServiceBankNameChanged extends MoneyServiceFormEvent {
  const MoneyServiceBankNameChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class MoneyServiceBankAccountChanged extends MoneyServiceFormEvent {
  const MoneyServiceBankAccountChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class MoneyServiceNoteChanged extends MoneyServiceFormEvent {
  const MoneyServiceNoteChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}
