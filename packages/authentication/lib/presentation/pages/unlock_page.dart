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

  @override
  Widget build(BuildContext context) {
    return BlocListener<UnlockBloc, UnlockState>(
      listenWhen: unlockListenWhen,
      listener: _onState,
      child: AuthFrame(
        fitChild: true,
        subtitle: 'กรอก PIN เพื่อเข้าใช้งาน',
        child: BlocBuilder<UnlockFormBloc, UnlockFormState>(
          builder: (context, formState) {
            final ready = formState is UnlockFormReady ? formState : null;
            return Column(
              children: [
                PinDots(
                  filled: ready?.maskedPin ?? '',
                  length: ready?.maxLength ?? 4,
                ),
                SizedBox(height: AppSpacing.sm.h),
                Expanded(
                  child: PinPad(
                    onDigit: (digit) => context.read<UnlockFormBloc>().add(
                      UnlockFormDigitPressed(digit),
                    ),
                    onBackspace: () => context.read<UnlockFormBloc>().add(
                      const UnlockFormBackspacePressed(),
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.sm.h),
                BlocBuilder<UnlockBloc, UnlockState>(
                  builder: (context, saveState) {
                    final isLoading = saveState is UnlockLoading;
                    return Column(
                      children: [
                        CommonButton(
                          label: 'เข้าสู่ระบบ',
                          isLoading: isLoading,
                          onPressed:
                              ready == null || !ready.isComplete || isLoading
                              ? null
                              : () => context.read<UnlockBloc>().add(
                                  UnlockSubmitted(ready.pin),
                                ),
                        ),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => context.read<UnlockBloc>().add(
                                  const UnlockSignOutRequested(),
                                ),
                          child: const Text('ใช้บัญชีอื่น'),
                        ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
