import 'package:equatable/equatable.dart';

sealed class LoginFormState extends Equatable {
  const LoginFormState();

  @override
  List<Object?> get props => [];
}

final class LoginFormReady extends LoginFormState {
  const LoginFormReady({
    this.email = '',
    this.password = '',
    this.passwordVisible = false,
  });

  final String email;
  final String password;
  final bool passwordVisible;

  bool get canSubmit => email.trim().contains('@') && password.isNotEmpty;

  LoginFormReady copyWith({
    String? email,
    String? password,
    bool? passwordVisible,
  }) {
    return LoginFormReady(
      email: email ?? this.email,
      password: password ?? this.password,
      passwordVisible: passwordVisible ?? this.passwordVisible,
    );
  }

  @override
  List<Object?> get props => [email, password, passwordVisible];
}
