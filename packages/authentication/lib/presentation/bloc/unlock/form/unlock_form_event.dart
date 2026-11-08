import 'package:equatable/equatable.dart';

sealed class UnlockFormEvent extends Equatable {
  const UnlockFormEvent();

  @override
  List<Object?> get props => [];
}

final class UnlockFormStarted extends UnlockFormEvent {
  const UnlockFormStarted();
}

final class UnlockFormDigitPressed extends UnlockFormEvent {
  const UnlockFormDigitPressed(this.digit);

  final String digit;

  @override
  List<Object?> get props => [digit];
}

final class UnlockFormBackspacePressed extends UnlockFormEvent {
  const UnlockFormBackspacePressed();
}

final class UnlockFormCleared extends UnlockFormEvent {
  const UnlockFormCleared();
}
