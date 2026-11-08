import 'package:equatable/equatable.dart';

sealed class SetupPinFormEvent extends Equatable {
  const SetupPinFormEvent();

  @override
  List<Object?> get props => [];
}

final class SetupPinFormStarted extends SetupPinFormEvent {
  const SetupPinFormStarted();
}

final class SetupPinFormDigitPressed extends SetupPinFormEvent {
  const SetupPinFormDigitPressed(this.digit);

  final String digit;

  @override
  List<Object?> get props => [digit];
}

final class SetupPinFormBackspacePressed extends SetupPinFormEvent {
  const SetupPinFormBackspacePressed();
}

final class SetupPinFormCleared extends SetupPinFormEvent {
  const SetupPinFormCleared();
}
