import 'package:authentication/presentation/bloc/login/form/login_form_bloc.dart';
import 'package:authentication/presentation/bloc/login/form/login_form_event.dart';
import 'package:authentication/presentation/bloc/login/form/login_form_state.dart';
import 'package:authentication/presentation/bloc/setup_pin/form/setup_pin_form_bloc.dart';
import 'package:authentication/presentation/bloc/setup_pin/form/setup_pin_form_event.dart';
import 'package:authentication/presentation/bloc/setup_pin/form/setup_pin_form_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'email form can submit only when email and password are filled',
    () async {
      final bloc = LoginFormBloc();
      addTearDown(bloc.close);

      bloc
        ..add(const LoginFormEmailChanged('manager@shop.com'))
        ..add(const LoginFormPasswordChanged('secret'));
      await bloc.stream.firstWhere(
        (state) => state is LoginFormReady && state.canSubmit,
      );

      final ready = bloc.state as LoginFormReady;
      expect(ready.canSubmit, isTrue);
      expect(ready.passwordVisible, isFalse);
    },
  );

  test('setup pin moves to confirm and rejects a mismatch', () async {
    final bloc = SetupPinFormBloc();
    addTearDown(bloc.close);

    for (final digit in ['1', '2', '3', '4']) {
      bloc.add(SetupPinFormDigitPressed(digit));
    }
    await bloc.stream.firstWhere(
      (state) => state is SetupPinFormReady && state.confirming,
    );

    for (final digit in ['9', '9', '9', '9']) {
      bloc.add(SetupPinFormDigitPressed(digit));
    }
    final mismatch =
        await bloc.stream.firstWhere(
              (state) => state is SetupPinFormReady && state.error != null,
            )
            as SetupPinFormReady;

    expect(mismatch.error, SetupPinFormError.mismatch);
    expect(mismatch.confirmPin, isEmpty);
    expect(mismatch.pin, '1234');
    expect(mismatch.isComplete, isFalse);
  });
}
