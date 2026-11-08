import 'package:equatable/equatable.dart';

sealed class UnlockState extends Equatable {
  const UnlockState();

  @override
  List<Object?> get props => [];
}

final class UnlockInitial extends UnlockState {
  const UnlockInitial();
}

final class UnlockLoading extends UnlockState {
  const UnlockLoading();
}

final class UnlockSuccess extends UnlockState {
  const UnlockSuccess();
}

final class UnlockFailure extends UnlockState {
  const UnlockFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class UnlockSignedOut extends UnlockState {
  const UnlockSignedOut();
}
