import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/customer_group.dart';
import 'member_form_event.dart';
import 'member_form_state.dart';

@injectable
class MemberFormBloc extends Bloc<MemberFormEvent, MemberFormState> {
  MemberFormBloc() : super(const MemberFormReady()) {
    on<MemberFormStarted>(_onStarted);
    on<MemberFormNameChanged>(_onNameChanged);
    on<MemberFormPhoneChanged>(_onPhoneChanged);
    on<MemberFormEmailChanged>(_onEmailChanged);
    on<MemberFormNoteChanged>(_onNoteChanged);
    on<MemberFormGroupChanged>(_onGroupChanged);
    on<MemberFormPointsChanged>(_onPointsChanged);
    on<MemberFormActiveChanged>(_onActiveChanged);
    on<MemberFormValidated>(_onValidated);
  }

  void _onStarted(MemberFormStarted event, Emitter<MemberFormState> emit) {
    final member = event.member;
    if (member == null) {
      emit(const MemberFormReady());
      return;
    }
    emit(
      MemberFormReady(
        memberId: member.id,
        code: member.code,
        name: member.name,
        phone: member.phone,
        email: member.email ?? '',
        note: member.note,
        customerGroup: parseCustomerGroup(member.customerGroup),
        pointsText: '${member.pointsBalance}',
        isActive: member.isActive,
      ),
    );
  }

  void _onNameChanged(
    MemberFormNameChanged event,
    Emitter<MemberFormState> emit,
  ) {
    final current = state;
    if (current is! MemberFormReady) return;
    emit(current.copyWith(name: event.name));
  }

  void _onPhoneChanged(
    MemberFormPhoneChanged event,
    Emitter<MemberFormState> emit,
  ) {
    final current = state;
    if (current is! MemberFormReady) return;
    emit(current.copyWith(phone: event.phone));
  }

  void _onEmailChanged(
    MemberFormEmailChanged event,
    Emitter<MemberFormState> emit,
  ) {
    final current = state;
    if (current is! MemberFormReady) return;
    emit(current.copyWith(email: event.email));
  }

  void _onNoteChanged(
    MemberFormNoteChanged event,
    Emitter<MemberFormState> emit,
  ) {
    final current = state;
    if (current is! MemberFormReady) return;
    emit(current.copyWith(note: event.note));
  }

  void _onGroupChanged(
    MemberFormGroupChanged event,
    Emitter<MemberFormState> emit,
  ) {
    final current = state;
    if (current is! MemberFormReady) return;
    emit(current.copyWith(customerGroup: event.customerGroup));
  }

  void _onPointsChanged(
    MemberFormPointsChanged event,
    Emitter<MemberFormState> emit,
  ) {
    final current = state;
    if (current is! MemberFormReady) return;
    emit(current.copyWith(pointsText: event.pointsText));
  }

  void _onActiveChanged(
    MemberFormActiveChanged event,
    Emitter<MemberFormState> emit,
  ) {
    final current = state;
    if (current is! MemberFormReady) return;
    emit(current.copyWith(isActive: event.isActive));
  }

  void _onValidated(MemberFormValidated event, Emitter<MemberFormState> emit) {
    final current = state;
    if (current is! MemberFormReady) return;
    emit(current.copyWith(showErrors: true));
  }
}
