import 'package:equatable/equatable.dart';

sealed class LoginFormEvent extends Equatable {
  const LoginFormEvent();

  @override
  List<Object?> get props => [];
}

final class LoginFormStarted extends LoginFormEvent {
  const LoginFormStarted();
}

final class LoginFormEmailChanged extends LoginFormEvent {
  const LoginFormEmailChanged(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class LoginFormPasswordChanged extends LoginFormEvent {
  const LoginFormPasswordChanged(this.password);

  final String password;

  @override
  List<Object?> get props => [password];
}

final class LoginFormPasswordVisibilityToggled extends LoginFormEvent {
  const LoginFormPasswordVisibilityToggled();
}

final class LoginFormPasswordCleared extends LoginFormEvent {
  const LoginFormPasswordCleared();
}

final class LoginFormRememberMeToggled extends LoginFormEvent {
  const LoginFormRememberMeToggled();
}

/// Persist or clear remembered email after a successful login.
final class LoginFormPersistRememberMeRequested extends LoginFormEvent {
  const LoginFormPersistRememberMeRequested();
}
