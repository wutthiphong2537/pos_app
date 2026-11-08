import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/authentication_routes.dart';
import '../../domain/entities/auth_gate.dart';
import '../bloc/login/form/login_form_bloc.dart';
import '../bloc/login/form/login_form_event.dart';
import '../bloc/login/form/login_form_state.dart';
import '../bloc/login/save/login_bloc.dart';
import '../bloc/login/save/login_event.dart';
import '../bloc/login/save/login_state.dart';
import '../widgets/auth_frame.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({
    required this.loginBlocFactory,
    required this.loginFormBlocFactory,
    super.key,
  });

  final LoginBloc Function() loginBlocFactory;
  final LoginFormBloc Function() loginFormBlocFactory;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => loginFormBlocFactory()..add(const LoginFormStarted()),
        ),
        BlocProvider(create: (_) => loginBlocFactory()),
      ],
      child: const _LoginView(),
    );
  }
}

bool loginListenWhen(LoginState previous, LoginState current) =>
    current is LoginSuccess || current is LoginFailure;

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginState(BuildContext context, LoginState state) {
    if (state is LoginFailure) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message)));
      _passwordController.clear();
      context.read<LoginFormBloc>().add(const LoginFormPasswordCleared());
      return;
    }
    if (state is! LoginSuccess) {
      return;
    }
    switch (state.gate) {
      case AuthGate.needsPinSetup:
        context.go(AuthenticationRoutes.setupPin);
      case AuthGate.locked:
        context.go(AuthenticationRoutes.unlock);
      case AuthGate.unlocked:
        context.go('/sales');
      case AuthGate.signedOut:
        break;
    }
  }

  void _submit(LoginFormReady ready) {
    context.read<LoginBloc>().add(
      LoginSubmitted(email: ready.email, password: ready.password),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listenWhen: loginListenWhen,
      listener: _onLoginState,
      child: AuthFrame(
        subtitle: 'เข้าสู่ระบบด้วยบัญชี Firebase ผู้จัดการ (อีเมล/รหัสผ่านจริง)',
        child: BlocBuilder<LoginFormBloc, LoginFormState>(
          builder: (context, formState) {
            final ready = formState is LoginFormReady ? formState : null;
            return BlocBuilder<LoginBloc, LoginState>(
              builder: (context, loginState) {
                final isLoading = loginState is LoginLoading;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonTextField(
                      controller: _emailController,
                      label: 'อีเมล',
                      hintText: 'manager@shop.com',
                      enabled: !isLoading,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      onChanged: (value) => context.read<LoginFormBloc>().add(
                        LoginFormEmailChanged(value),
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm.h),
                    CommonTextField(
                      controller: _passwordController,
                      label: 'รหัสผ่าน',
                      enabled: !isLoading,
                      obscureText: !(ready?.passwordVisible ?? false),
                      textInputAction: TextInputAction.done,
                      onChanged: (value) => context.read<LoginFormBloc>().add(
                        LoginFormPasswordChanged(value),
                      ),
                      onSubmitted: (_) {
                        if (ready != null && ready.canSubmit && !isLoading) {
                          _submit(ready);
                        }
                      },
                      suffixIcon: IconButton(
                        onPressed: isLoading
                            ? null
                            : () => context.read<LoginFormBloc>().add(
                                const LoginFormPasswordVisibilityToggled(),
                              ),
                        icon: Icon(
                          ready?.passwordVisible ?? false
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg.h),
                    CommonButton(
                      label: 'เข้าสู่ระบบ',
                      isLoading: isLoading,
                      onPressed: ready == null || !ready.canSubmit || isLoading
                          ? null
                          : () => _submit(ready),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
