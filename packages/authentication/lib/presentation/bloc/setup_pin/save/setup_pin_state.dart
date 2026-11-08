import 'package:equatable/equatable.dart';

sealed class SetupPinState extends Equatable {
  const SetupPinState();

  @override
  List<Object?> get props => [];
}

final class SetupPinInitial extends SetupPinState {
  const SetupPinInitial();
}

final class SetupPinLoading extends SetupPinState {
  const SetupPinLoading();
}

final class SetupPinSuccess extends SetupPinState {
  const SetupPinSuccess();
}

final class SetupPinFailure extends SetupPinState {
  const SetupPinFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class SetupPinSignedOut extends SetupPinState {
  const SetupPinSignedOut();
}
