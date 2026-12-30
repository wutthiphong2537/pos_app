import 'package:equatable/equatable.dart';

import '../../../domain/entities/member_dashboard_entity.dart';
import '../../../domain/entities/member_entity.dart';

sealed class MembersState extends Equatable {
  const MembersState();

  @override
  List<Object?> get props => [];
}

final class MembersInitial extends MembersState {
  const MembersInitial();
}

final class MembersLoading extends MembersState {
  const MembersLoading();
}

final class MembersReady extends MembersState {
  const MembersReady({
    required this.query,
    required this.members,
    this.selectedId,
    this.dashboard,
    this.dashboardLoading = false,
    this.dashboardError,
  });

  final String query;
  final List<MemberEntity> members;
  final String? selectedId;
  final MemberDashboardEntity? dashboard;
  final bool dashboardLoading;
  final String? dashboardError;

  MembersReady copyWith({
    String? query,
    List<MemberEntity>? members,
    String? selectedId,
    MemberDashboardEntity? dashboard,
    bool? dashboardLoading,
    String? dashboardError,
    bool clearDashboard = false,
    bool clearDashboardError = false,
  }) {
    return MembersReady(
      query: query ?? this.query,
      members: members ?? this.members,
      selectedId: selectedId ?? this.selectedId,
      dashboard: clearDashboard ? null : dashboard ?? this.dashboard,
      dashboardLoading: dashboardLoading ?? this.dashboardLoading,
      dashboardError: clearDashboardError
          ? null
          : dashboardError ?? this.dashboardError,
    );
  }

  @override
  List<Object?> get props => [
    query,
    members,
    selectedId,
    dashboard,
    dashboardLoading,
    dashboardError,
  ];
}

final class MembersFailure extends MembersState {
  const MembersFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
