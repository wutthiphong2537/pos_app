import 'package:equatable/equatable.dart';

sealed class MemberSaveState extends Equatable {
  const MemberSaveState();

  @override
  List<Object?> get props => [];
}

final class MemberSaveInitial extends MemberSaveState {
  const MemberSaveInitial();
}

final class MemberSaveLoading extends MemberSaveState {
  const MemberSaveLoading();
}

final class MemberSaveSuccess extends MemberSaveState {
  const MemberSaveSuccess({required this.customerId, required this.message});

  final String customerId;
  final String message;

  @override
  List<Object?> get props => [customerId, message];
}

final class MemberSaveFailure extends MemberSaveState {
  const MemberSaveFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
