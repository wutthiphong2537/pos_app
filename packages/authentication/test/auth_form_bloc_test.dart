import 'package:authentication/domain/repositories/remembered_login_store.dart';
import 'package:authentication/presentation/bloc/login/form/login_form_bloc.dart';
import 'package:authentication/presentation/bloc/login/form/login_form_event.dart';
import 'package:authentication/presentation/bloc/login/form/login_form_state.dart';
import 'package:authentication/presentation/bloc/setup_pin/form/setup_pin_form_bloc.dart';
import 'package:authentication/presentation/bloc/setup_pin/form/setup_pin_form_event.dart';
import 'package:authentication/presentation/bloc/setup_pin/form/setup_pin_form_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRememberedLoginStore implements RememberedLoginStore {
  bool rememberMe = false;
  String? email;

  @override
  Future<void> clear() async {
    rememberMe = false;
    email = null;
  }

  @override
  Future<String?> readEmail() async => email;

  @override
  Future<bool> readRememberMe() async => rememberMe;

  @override
  Future<void> saveEmail(String value) async {
    rememberMe = true;
    email = value;
  }
}

void main() {
  test(
    'email form can submit only when email and password are filled',
    () async {
      final bloc = LoginFormBloc(_FakeRememberedLoginStore());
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

  test('remember me loads saved email on start and persists after toggle', () async {
    final store = _FakeRememberedLoginStore()
      ..rememberMe = true
      ..email = 'saved@shop.com';
    final bloc = LoginFormBloc(store);
    addTearDown(bloc.close);

    bloc.add(const LoginFormStarted());
    final hydrated =
        await bloc.stream.firstWhere(
              (state) =>
                  state is LoginFormReady && state.email == 'saved@shop.com',
            )
            as LoginFormReady;
    expect(hydrated.rememberMe, isTrue);

    bloc.add(const LoginFormRememberMeToggled());
    await bloc.stream.firstWhere(
      (state) => state is LoginFormReady && !state.rememberMe,
    );
    bloc.add(const LoginFormPersistRememberMeRequested());
    await Future<void>.delayed(Duration.zero);
    expect(store.rememberMe, isFalse);
    expect(store.email, isNull);
  });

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
