import 'package:equatable/equatable.dart';

sealed class UnlockEvent extends Equatable {
  const UnlockEvent();

  @override
  List<Object?> get props => [];
}

final class UnlockSubmitted extends UnlockEvent {
  const UnlockSubmitted(this.pin);

  final String pin;

  @override
  List<Object?> get props => [pin];
}

final class UnlockSignOutRequested extends UnlockEvent {
  const UnlockSignOutRequested();
}
