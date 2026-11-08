import 'package:equatable/equatable.dart';

sealed class SetupPinEvent extends Equatable {
  const SetupPinEvent();

  @override
  List<Object?> get props => [];
}

final class SetupPinSubmitted extends SetupPinEvent {
  const SetupPinSubmitted(this.pin);

  final String pin;

  @override
  List<Object?> get props => [pin];
}

final class SetupPinSignOutRequested extends SetupPinEvent {
  const SetupPinSignOutRequested();
}
