import 'package:equatable/equatable.dart';

sealed class MembersEvent extends Equatable {
  const MembersEvent();

  @override
  List<Object?> get props => [];
}

final class MembersStarted extends MembersEvent {
  const MembersStarted();
}

final class MembersSearchChanged extends MembersEvent {
  const MembersSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class MemberSelected extends MembersEvent {
  const MemberSelected(this.customerId);

  final String customerId;

  @override
  List<Object?> get props => [customerId];
}

final class MembersRefreshRequested extends MembersEvent {
  const MembersRefreshRequested();
}

final class MembersMemberSaved extends MembersEvent {
  const MembersMemberSaved(this.customerId);

  final String customerId;

  @override
  List<Object?> get props => [customerId];
}
