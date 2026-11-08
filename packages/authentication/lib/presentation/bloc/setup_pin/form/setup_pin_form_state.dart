import 'package:equatable/equatable.dart';

enum SetupPinFormError { mismatch }

sealed class SetupPinFormState extends Equatable {
  const SetupPinFormState();

  @override
  List<Object?> get props => [];
}

final class SetupPinFormReady extends SetupPinFormState {
  const SetupPinFormReady({
    this.pin = '',
    this.confirmPin = '',
    this.confirming = false,
    this.error,
    this.maxLength = 4,
  });

  final String pin;
  final String confirmPin;
  final bool confirming;
  final SetupPinFormError? error;
  final int maxLength;

  String get activePin => confirming ? confirmPin : pin;

  bool get isComplete =>
      confirming &&
      confirmPin.length == maxLength &&
      confirmPin == pin &&
      error == null;

  String masked(String value) => List.filled(value.length, '•').join();

  SetupPinFormReady copyWith({
    String? pin,
    String? confirmPin,
    bool? confirming,
    SetupPinFormError? error,
    bool clearError = false,
    int? maxLength,
  }) {
    return SetupPinFormReady(
      pin: pin ?? this.pin,
      confirmPin: confirmPin ?? this.confirmPin,
      confirming: confirming ?? this.confirming,
      error: clearError ? null : error ?? this.error,
      maxLength: maxLength ?? this.maxLength,
    );
  }

  @override
  List<Object?> get props => [pin, confirmPin, confirming, error, maxLength];
}
