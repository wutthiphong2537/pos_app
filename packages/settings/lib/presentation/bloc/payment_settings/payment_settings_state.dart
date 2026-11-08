import 'package:equatable/equatable.dart';

sealed class PaymentSettingsState extends Equatable {
  const PaymentSettingsState();

  @override
  List<Object?> get props => [];
}

final class PaymentSettingsInitial extends PaymentSettingsState {
  const PaymentSettingsInitial();
}

final class PaymentSettingsReady extends PaymentSettingsState {
  const PaymentSettingsReady({
    required this.promptPayId,
    this.isSaving = false,
    this.message,
  });

  final String promptPayId;
  final bool isSaving;
  final String? message;

  PaymentSettingsReady copyWith({
    String? promptPayId,
    bool? isSaving,
    String? message,
    bool clearMessage = false,
  }) {
    return PaymentSettingsReady(
      promptPayId: promptPayId ?? this.promptPayId,
      isSaving: isSaving ?? this.isSaving,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [promptPayId, isSaving, message];
}

final class PaymentSettingsFailure extends PaymentSettingsState {
  const PaymentSettingsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
