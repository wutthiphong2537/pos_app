import 'package:equatable/equatable.dart';

import '../../../../domain/entities/member_entity.dart';

sealed class MemberFormEvent extends Equatable {
  const MemberFormEvent();

  @override
  List<Object?> get props => [];
}

final class MemberFormStarted extends MemberFormEvent {
  const MemberFormStarted({this.member});

  final MemberEntity? member;

  @override
  List<Object?> get props => [member];
}

final class MemberFormNameChanged extends MemberFormEvent {
  const MemberFormNameChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class MemberFormPhoneChanged extends MemberFormEvent {
  const MemberFormPhoneChanged(this.phone);

  final String phone;

  @override
  List<Object?> get props => [phone];
}

final class MemberFormEmailChanged extends MemberFormEvent {
  const MemberFormEmailChanged(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class MemberFormNoteChanged extends MemberFormEvent {
  const MemberFormNoteChanged(this.note);

  final String note;

  @override
  List<Object?> get props => [note];
}

final class MemberFormGroupChanged extends MemberFormEvent {
  const MemberFormGroupChanged(this.customerGroup);

  final String customerGroup;

  @override
  List<Object?> get props => [customerGroup];
}

final class MemberFormPointsChanged extends MemberFormEvent {
  const MemberFormPointsChanged(this.pointsText);

  final String pointsText;

  @override
  List<Object?> get props => [pointsText];
}

final class MemberFormActiveChanged extends MemberFormEvent {
  const MemberFormActiveChanged(this.isActive);

  final bool isActive;

  @override
  List<Object?> get props => [isActive];
}

final class MemberFormValidated extends MemberFormEvent {
  const MemberFormValidated();
}
