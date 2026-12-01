import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/authentication_routes.dart';
import '../bloc/setup_pin/form/setup_pin_form_bloc.dart';
import '../bloc/setup_pin/form/setup_pin_form_event.dart';
import '../bloc/setup_pin/form/setup_pin_form_state.dart';
import '../bloc/setup_pin/save/setup_pin_bloc.dart';
import '../bloc/setup_pin/save/setup_pin_event.dart';
import '../bloc/setup_pin/save/setup_pin_state.dart';
import '../widgets/auth_frame.dart';
import '../widgets/pin_dots.dart';
import '../widgets/pin_pad.dart';

class SetupPinPage extends StatelessWidget {
  const SetupPinPage({
    required this.setupPinBlocFactory,
    required this.setupPinFormBlocFactory,
    super.key,
  });

  final SetupPinBloc Function() setupPinBlocFactory;
  final SetupPinFormBloc Function() setupPinFormBlocFactory;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              setupPinFormBlocFactory()..add(const SetupPinFormStarted()),
        ),
        BlocProvider(create: (_) => setupPinBlocFactory()),
      ],
      child: const _SetupPinView(),
    );
  }
}

bool setupPinListenWhen(SetupPinState previous, SetupPinState current) =>
    current is SetupPinSuccess ||
    current is SetupPinFailure ||
    current is SetupPinSignedOut;

bool setupPinFormAutoSubmitWhen(
  SetupPinFormState previous,
  SetupPinFormState current,
) {
  final wasComplete = previous is SetupPinFormReady && previous.isComplete;
  final isComplete = current is SetupPinFormReady && current.isComplete;
  return !wasComplete && isComplete;
}

class _SetupPinView extends StatelessWidget {
  const _SetupPinView();

  void _onState(BuildContext context, SetupPinState state) {
    if (state is SetupPinFailure) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message)));
      context.read<SetupPinFormBloc>().add(const SetupPinFormCleared());
      return;
    }
    if (state is SetupPinSignedOut) {
      context.go(AuthenticationRoutes.login);
      return;
    }
    if (state is SetupPinSuccess) {
      context.go('/sales');
    }
  }

  void _onFormReady(BuildContext context, SetupPinFormState state) {
    if (context.read<SetupPinBloc>().state is SetupPinLoading) {
      return;
    }
    final ready = state as SetupPinFormReady;
    context.read<SetupPinBloc>().add(SetupPinSubmitted(ready.pin));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SetupPinBloc, SetupPinState>(
          listenWhen: setupPinListenWhen,
          listener: _onState,
        ),
        BlocListener<SetupPinFormBloc, SetupPinFormState>(
          listenWhen: setupPinFormAutoSubmitWhen,
          listener: _onFormReady,
        ),
      ],
      child: BlocBuilder<SetupPinFormBloc, SetupPinFormState>(
        builder: (context, formState) {
          final ready = formState is SetupPinFormReady ? formState : null;
          return AuthFrame(
            fitChild: true,
            subtitle: ready?.confirming ?? false
                ? 'กรอก PIN อีกครั้งเพื่อยืนยัน'
                : 'ตั้ง PIN 4 หลักสำหรับเปิดแอปครั้งถัดไป',
            child: BlocBuilder<SetupPinBloc, SetupPinState>(
              builder: (context, saveState) {
                final isLoading = saveState is SetupPinLoading;
                return CommonCard(
                  width: 360.w,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl.w,
                    vertical: AppSpacing.xl.h,
                  ),
                  backgroundColor: AppColors.surface,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.pin_outlined,
                        size: 36.w,
                        color: AppColors.primary,
                      ),
                      SizedBox(height: AppSpacing.lg.h),
                      PinDots(
                        filled: ready?.masked(ready.activePin) ?? '',
                        length: ready?.maxLength ?? 4,
                      ),
                      if (ready?.error == SetupPinFormError.mismatch) ...[
                        SizedBox(height: AppSpacing.sm.h),
                        Text(
                          'PIN ไม่ตรงกัน ลองใหม่อีกครั้ง',
                          style: AppTypography.bodyM.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                      SizedBox(height: AppSpacing.xl.h),
                      PinPad(
                        enabled: !isLoading,
                        onDigit: (digit) =>
                            context.read<SetupPinFormBloc>().add(
                              SetupPinFormDigitPressed(digit),
                            ),
                        onBackspace: () =>
                            context.read<SetupPinFormBloc>().add(
                              const SetupPinFormBackspacePressed(),
                            ),
                      ),
                      SizedBox(height: AppSpacing.lg.h),
                      if (isLoading)
                        SizedBox(
                          width: 28.w,
                          height: 28.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      else
                        TextButton(
                          onPressed: () => context.read<SetupPinBloc>().add(
                            const SetupPinSignOutRequested(),
                          ),
                          child: Text(
                            'ใช้บัญชีอื่น',
                            style: AppTypography.bodyM.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
