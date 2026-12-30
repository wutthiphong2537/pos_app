import 'package:equatable/equatable.dart';

import '../../../../domain/save_member_input.dart';

sealed class MemberSaveEvent extends Equatable {
  const MemberSaveEvent();

  @override
  List<Object?> get props => [];
}

final class MemberSaveReset extends MemberSaveEvent {
  const MemberSaveReset();
}

final class MemberSaveSubmitted extends MemberSaveEvent {
  const MemberSaveSubmitted(this.input);

  final SaveMemberInput input;

  @override
  List<Object?> get props => [input];
}

final class MemberActiveSubmitted extends MemberSaveEvent {
  const MemberActiveSubmitted({required this.id, required this.isActive});

  final String id;
  final bool isActive;

  @override
  List<Object?> get props => [id, isActive];
}
