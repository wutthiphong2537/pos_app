import 'package:equatable/equatable.dart';

sealed class SaveProductState extends Equatable {
  const SaveProductState();

  @override
  List<Object?> get props => [];
}

final class SaveProductInitial extends SaveProductState {
  const SaveProductInitial();
}

final class SaveProductLoading extends SaveProductState {
  const SaveProductLoading();
}

final class SaveProductSuccess extends SaveProductState {
  const SaveProductSuccess();
}

final class DeactivateProductSuccess extends SaveProductState {
  const DeactivateProductSuccess();
}

final class SaveProductFailure extends SaveProductState {
  const SaveProductFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
