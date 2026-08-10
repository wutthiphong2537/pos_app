import 'package:equatable/equatable.dart';

sealed class LoginFormEvent extends Equatable {
  const LoginFormEvent();

  @override
  List<Object?> get props => [];
}

final class LoginFormStarted extends LoginFormEvent {
  const LoginFormStarted();
}

final class LoginFormDigitPressed extends LoginFormEvent {
  const LoginFormDigitPressed(this.digit);

  final String digit;

  @override
  List<Object?> get props => [digit];
}

final class LoginFormBackspacePressed extends LoginFormEvent {
  const LoginFormBackspacePressed();
}

final class LoginFormCleared extends LoginFormEvent {
  const LoginFormCleared();
}
