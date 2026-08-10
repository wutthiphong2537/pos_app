import 'package:equatable/equatable.dart';

sealed class LoginFormState extends Equatable {
  const LoginFormState();

  @override
  List<Object?> get props => [];
}

final class LoginFormReady extends LoginFormState {
  const LoginFormReady({
    this.pin = '',
    this.maxLength = 4,
  });

  final String pin;
  final int maxLength;

  bool get isComplete => pin.length == maxLength;

  String get maskedPin => List.filled(pin.length, '•').join();

  LoginFormReady copyWith({
    String? pin,
    int? maxLength,
  }) {
    return LoginFormReady(
      pin: pin ?? this.pin,
      maxLength: maxLength ?? this.maxLength,
    );
  }

  @override
  List<Object?> get props => [pin, maxLength];
}
