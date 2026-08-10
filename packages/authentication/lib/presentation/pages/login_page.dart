import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/login/form/login_form_bloc.dart';
import '../bloc/login/form/login_form_event.dart';
import '../bloc/login/form/login_form_state.dart';
import '../bloc/login/save/login_bloc.dart';
import '../bloc/login/save/login_event.dart';
import '../bloc/login/save/login_state.dart';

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
        BlocProvider(create: (_) => loginFormBlocFactory()..add(const LoginFormStarted())),
        BlocProvider(create: (_) => loginBlocFactory()),
      ],
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          context.go('/sales');
        }
        if (state is LoginFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
          context.read<LoginFormBloc>().add(const LoginFormCleared());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 360.w),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xl.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('POS Mini Mart', style: AppTypography.displayTitle),
                  SizedBox(height: AppSpacing.sm.h),
                  Text(
                    'กรอก PIN เพื่อเข้าใช้งาน',
                    style: AppTypography.bodyM.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xl.h),
                  BlocBuilder<LoginFormBloc, LoginFormState>(
                    builder: (context, state) {
                      final ready = state is LoginFormReady ? state : null;
                      return Column(
                        children: [
                          Text(
                            ready?.maskedPin.padRight(ready.maxLength, '○') ?? '○○○○',
                            style: AppTypography.displayTitle.copyWith(
                              letterSpacing: 12.sp,
                              fontSize: 32.sp,
                            ),
                          ),
                          SizedBox(height: AppSpacing.lg.h),
                          _PinPad(
                            onDigit: (digit) => context
                                .read<LoginFormBloc>()
                                .add(LoginFormDigitPressed(digit)),
                            onBackspace: () => context
                                .read<LoginFormBloc>()
                                .add(const LoginFormBackspacePressed()),
                          ),
                          SizedBox(height: AppSpacing.md.h),
                          BlocBuilder<LoginBloc, LoginState>(
                            builder: (context, loginState) {
                              final isLoading = loginState is LoginLoading;
                              return SizedBox(
                                width: double.infinity,
                                height: 48.h,
                                child: FilledButton(
                                  onPressed: ready == null ||
                                          !ready.isComplete ||
                                          isLoading
                                      ? null
                                      : () => context.read<LoginBloc>().add(
                                            LoginSubmitted(ready.pin),
                                          ),
                                  child: isLoading
                                      ? SizedBox(
                                          width: 20.w,
                                          height: 20.w,
                                          child: const CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.onPrimary,
                                          ),
                                        )
                                      : const Text('เข้าสู่ระบบ'),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: AppSpacing.md.h),
                          Text(
                            'ทดสอบ: ผู้จัดการ 1234 / แคชเชียร์ 0000',
                            style: AppTypography.captionM.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinPad extends StatelessWidget {
  const _PinPad({
    required this.onDigit,
    required this.onBackspace,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.sm.h,
        crossAxisSpacing: AppSpacing.sm.w,
        childAspectRatio: 1.6,
      ),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];
        if (key.isEmpty) {
          return const SizedBox.shrink();
        }

        return OutlinedButton(
          onPressed: key == '⌫' ? onBackspace : () => onDigit(key),
          child: Text(
            key,
            style: AppTypography.headingH4.copyWith(fontSize: 18.sp),
          ),
        );
      },
    );
  }
}
