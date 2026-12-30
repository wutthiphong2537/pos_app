import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/member_entity.dart';
import '../../../domain/usecases/member_usecases.dart';
import 'members_event.dart';
import 'members_state.dart';

@injectable
class MembersBloc extends Bloc<MembersEvent, MembersState> {
  MembersBloc(this._searchMembers, this._loadDashboard)
    : super(const MembersInitial()) {
    on<MembersStarted>(_onStarted);
    on<MembersSearchChanged>(_onSearchChanged);
    on<MemberSelected>(_onSelected);
    on<MembersRefreshRequested>(_onRefresh);
    on<MembersMemberSaved>(_onMemberSaved);
  }

  final SearchMembersUseCase _searchMembers;
  final LoadMemberDashboardUseCase _loadDashboard;

  Future<void> _onStarted(
    MembersStarted event,
    Emitter<MembersState> emit,
  ) async {
    emit(const MembersLoading());
    await _reload(emit, query: '', selectedId: null);
  }

  Future<void> _onSearchChanged(
    MembersSearchChanged event,
    Emitter<MembersState> emit,
  ) async {
    final current = state;
    final selectedId = current is MembersReady ? current.selectedId : null;
    await _reload(emit, query: event.query, selectedId: selectedId);
  }

  Future<void> _onSelected(
    MemberSelected event,
    Emitter<MembersState> emit,
  ) async {
    final current = state;
    if (current is! MembersReady) return;
    emit(
      current.copyWith(
        selectedId: event.customerId,
        dashboardLoading: true,
        clearDashboardError: true,
      ),
    );
    await _loadSelected(emit, event.customerId);
  }

  Future<void> _onMemberSaved(
    MembersMemberSaved event,
    Emitter<MembersState> emit,
  ) async {
    final current = state;
    final query = current is MembersReady ? current.query : '';
    await _reload(emit, query: query, selectedId: event.customerId);
  }

  Future<void> _onRefresh(
    MembersRefreshRequested event,
    Emitter<MembersState> emit,
  ) async {
    final current = state;
    if (current is MembersReady) {
      await _reload(emit, query: current.query, selectedId: current.selectedId);
      return;
    }
    emit(const MembersLoading());
    await _reload(emit, query: '', selectedId: null);
  }

  Future<void> _reload(
    Emitter<MembersState> emit, {
    required String query,
    required String? selectedId,
  }) async {
    try {
      final members = await _searchMembers(query);
      final nextId = _resolveSelectedId(members, selectedId);
      emit(
        MembersReady(
          query: query,
          members: members,
          selectedId: nextId,
          dashboardLoading: nextId != null,
        ),
      );
      if (nextId != null) {
        await _loadSelected(emit, nextId);
      }
    } on Object catch (error) {
      emit(MembersFailure(error.toString()));
    }
  }

  Future<void> _loadSelected(
    Emitter<MembersState> emit,
    String customerId,
  ) async {
    final current = state;
    if (current is! MembersReady) return;
    try {
      final dashboard = await _loadDashboard(customerId);
      final latest = state;
      if (latest is! MembersReady || latest.selectedId != customerId) {
        return;
      }
      if (dashboard == null) {
        emit(
          latest.copyWith(
            dashboardLoading: false,
            dashboardError: 'ไม่พบสมาชิกนี้แล้ว',
            clearDashboard: true,
          ),
        );
        return;
      }
      emit(
        latest.copyWith(
          dashboard: dashboard,
          dashboardLoading: false,
          clearDashboardError: true,
        ),
      );
    } on Object catch (error) {
      final latest = state;
      if (latest is! MembersReady || latest.selectedId != customerId) {
        return;
      }
      emit(
        latest.copyWith(
          dashboardLoading: false,
          dashboardError: error.toString(),
        ),
      );
    }
  }

  String? _resolveSelectedId(List<MemberEntity> members, String? selectedId) {
    if (members.isEmpty) return null;
    if (selectedId != null &&
        members.any((member) => member.id == selectedId)) {
      return selectedId;
    }
    return members.first.id;
  }
}
