import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/member_save_exception.dart';
import '../../../../domain/usecases/member_usecases.dart';
import 'member_save_event.dart';
import 'member_save_state.dart';

@injectable
class MemberSaveBloc extends Bloc<MemberSaveEvent, MemberSaveState> {
  MemberSaveBloc(this._saveMember, this._setMemberActive)
    : super(const MemberSaveInitial()) {
    on<MemberSaveReset>(_onReset);
    on<MemberSaveSubmitted>(_onSubmitted);
    on<MemberActiveSubmitted>(_onActiveSubmitted);
  }

  final SaveMemberUseCase _saveMember;
  final SetMemberActiveUseCase _setMemberActive;

  void _onReset(MemberSaveReset event, Emitter<MemberSaveState> emit) {
    emit(const MemberSaveInitial());
  }

  Future<void> _onSubmitted(
    MemberSaveSubmitted event,
    Emitter<MemberSaveState> emit,
  ) async {
    emit(const MemberSaveLoading());
    try {
      final id = await _saveMember(event.input);
      emit(
        MemberSaveSuccess(
          customerId: id,
          message: event.input.id == null
              ? 'เพิ่มสมาชิกแล้ว'
              : 'บันทึกสมาชิกแล้ว',
        ),
      );
    } on MemberSaveException catch (error) {
      emit(MemberSaveFailure(error.message));
    } on Object catch (error) {
      emit(MemberSaveFailure(error.toString()));
    }
  }

  Future<void> _onActiveSubmitted(
    MemberActiveSubmitted event,
    Emitter<MemberSaveState> emit,
  ) async {
    emit(const MemberSaveLoading());
    try {
      await _setMemberActive(
        SetMemberActiveParams(id: event.id, isActive: event.isActive),
      );
      emit(
        MemberSaveSuccess(
          customerId: event.id,
          message: event.isActive ? 'เปิดใช้สมาชิกแล้ว' : 'ปิดใช้สมาชิกแล้ว',
        ),
      );
    } on MemberSaveException catch (error) {
      emit(MemberSaveFailure(error.message));
    } on Object catch (error) {
      emit(MemberSaveFailure(error.toString()));
    }
  }
}
