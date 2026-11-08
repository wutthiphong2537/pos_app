import 'package:equatable/equatable.dart';

sealed class PaymentSettingsEvent extends Equatable {
  const PaymentSettingsEvent();

  @override
  List<Object?> get props => [];
}

final class PaymentSettingsStarted extends PaymentSettingsEvent {
  const PaymentSettingsStarted();
}

final class PaymentSettingsPromptPayChanged extends PaymentSettingsEvent {
  const PaymentSettingsPromptPayChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class PaymentSettingsSaved extends PaymentSettingsEvent {
  const PaymentSettingsSaved();
}
