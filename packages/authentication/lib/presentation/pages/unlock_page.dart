import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/authentication_routes.dart';
import '../bloc/unlock/form/unlock_form_bloc.dart';
import '../bloc/unlock/form/unlock_form_event.dart';
import '../bloc/unlock/form/unlock_form_state.dart';
import '../bloc/unlock/save/unlock_bloc.dart';
import '../bloc/unlock/save/unlock_event.dart';
import '../bloc/unlock/save/unlock_state.dart';
import '../widgets/auth_frame.dart';
import '../widgets/pin_dots.dart';
import '../widgets/pin_pad.dart';

class UnlockPage extends StatelessWidget {
  const UnlockPage({
    required this.unlockBlocFactory,
    required this.unlockFormBlocFactory,
    super.key,
  });

  final UnlockBloc Function() unlockBlocFactory;
  final UnlockFormBloc Function() unlockFormBlocFactory;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              unlockFormBlocFactory()..add(const UnlockFormStarted()),
        ),
        BlocProvider(create: (_) => unlockBlocFactory()),
      ],
      child: const _UnlockView(),
    );
  }
}

bool unlockListenWhen(UnlockState previous, UnlockState current) =>
    current is UnlockSuccess ||
    current is UnlockFailure ||
    current is UnlockSignedOut;

bool unlockFormAutoSubmitWhen(
  UnlockFormState previous,
  UnlockFormState current,
) {
  final wasComplete = previous is UnlockFormReady && previous.isComplete;
  final isComplete = current is UnlockFormReady && current.isComplete;
  return !wasComplete && isComplete;
}

class _UnlockView extends StatelessWidget {
  const _UnlockView();

  void _onState(BuildContext context, UnlockState state) {
    if (state is UnlockFailure) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message)));
      context.read<UnlockFormBloc>().add(const UnlockFormCleared());
      return;
    }
    if (state is UnlockSignedOut) {
      context.go(AuthenticationRoutes.login);
      return;
    }
    if (state is UnlockSuccess) {
      context.go('/sales');
    }
  }

  void _onFormReady(BuildContext context, UnlockFormState state) {
    if (context.read<UnlockBloc>().state is UnlockLoading) {
      return;
    }
    final ready = state as UnlockFormReady;
    context.read<UnlockBloc>().add(UnlockSubmitted(ready.pin));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<UnlockBloc, UnlockState>(
          listenWhen: unlockListenWhen,
          listener: _onState,
        ),
        BlocListener<UnlockFormBloc, UnlockFormState>(
          listenWhen: unlockFormAutoSubmitWhen,
          listener: _onFormReady,
        ),
      ],
      child: AuthFrame(
        fitChild: true,
        subtitle: 'กรอก PIN เพื่อเข้าใช้งาน',
        child: BlocBuilder<UnlockFormBloc, UnlockFormState>(
          builder: (context, formState) {
            final ready = formState is UnlockFormReady ? formState : null;
            return BlocBuilder<UnlockBloc, UnlockState>(
              builder: (context, saveState) {
                final isLoading = saveState is UnlockLoading;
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
                        Icons.lock_outline_rounded,
                        size: 36.w,
                        color: AppColors.primary,
                      ),
                      SizedBox(height: AppSpacing.lg.h),
                      PinDots(
                        filled: ready?.maskedPin ?? '',
                        length: ready?.maxLength ?? 4,
                      ),
                      SizedBox(height: AppSpacing.xl.h),
                      PinPad(
                        enabled: !isLoading,
                        onDigit: (digit) => context.read<UnlockFormBloc>().add(
                          UnlockFormDigitPressed(digit),
                        ),
                        onBackspace: () => context.read<UnlockFormBloc>().add(
                          const UnlockFormBackspacePressed(),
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
                          onPressed: () => context.read<UnlockBloc>().add(
                            const UnlockSignOutRequested(),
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
            );
          },
        ),
      ),
    );
  }
}
