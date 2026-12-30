import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../domain/entities/member_entity.dart';
import '../bloc/member_save/save/member_save_bloc.dart';
import '../bloc/member_save/save/member_save_event.dart';
import '../bloc/member_save/save/member_save_state.dart';
import '../bloc/members/members_bloc.dart';
import '../bloc/members/members_event.dart';
import '../bloc/members/members_state.dart';
import '../widgets/member_dashboard_panel.dart';
import '../widgets/member_form_dialog.dart';
import '../widgets/member_list_tile.dart';

class MembersPage extends StatefulWidget {
  const MembersPage({super.key});

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  final _searchController = TextEditingController();
  StreamSubscription<void>? _customersSub;
  MembersBloc? _bloc;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _customersSub = GetIt.I<SyncService>().customersChangedStream.listen((_) {
      _bloc?.add(const MembersRefreshRequested());
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      _bloc?.add(MembersSearchChanged(value));
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    unawaited(_customersSub?.cancel());
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final bloc = GetIt.I<MembersBloc>()..add(const MembersStarted());
            _bloc = bloc;
            return bloc;
          },
        ),
        BlocProvider(create: (_) => GetIt.I<MemberSaveBloc>()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocListener<MemberSaveBloc, MemberSaveState>(
            listenWhen: membersSaveListenWhen,
            listener: membersSaveListener,
            child: BlocBuilder<MembersBloc, MembersState>(
              builder: (context, state) {
                return switch (state) {
                  MembersInitial() || MembersLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  MembersFailure(:final message) => Center(
                    child: Text(message),
                  ),
                  MembersReady() => _MembersBody(
                    state: state,
                    searchController: _searchController,
                    onSearchChanged: _onSearchChanged,
                  ),
                };
              },
            ),
          ),
        ),
      ),
    );
  }
}

bool membersSaveListenWhen(MemberSaveState previous, MemberSaveState current) {
  return current is MemberSaveSuccess || current is MemberSaveFailure;
}

void membersSaveListener(BuildContext context, MemberSaveState state) {
  if (state is MemberSaveSuccess) {
    context.read<MembersBloc>().add(MembersMemberSaved(state.customerId));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(state.message)));
    context.read<MemberSaveBloc>().add(const MemberSaveReset());
    return;
  }
  if (state is MemberSaveFailure) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(state.message)));
  }
}

class _MembersBody extends StatelessWidget {
  const _MembersBody({
    required this.state,
    required this.searchController,
    required this.onSearchChanged,
  });

  final MembersReady state;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  Future<void> _toggleActive(BuildContext context, MemberEntity member) async {
    final nextActive = !member.isActive;
    final confirmed = await CommonDialog.showConfirm(
      context: context,
      title: nextActive ? 'เปิดใช้สมาชิก' : 'ปิดใช้สมาชิก',
      message: nextActive
          ? 'เปิดใช้ ${member.name} เพื่อเลือกตอนขายได้อีกครั้ง'
          : 'ปิดใช้ ${member.name} แล้วจะเลือกตอนขายไม่ได้',
      cancelLabel: 'ยกเลิก',
      confirmLabel: nextActive ? 'เปิดใช้' : 'ปิดใช้',
    );
    if (confirmed != true || !context.mounted) return;
    context.read<MemberSaveBloc>().add(
      MemberActiveSubmitted(id: member.id, isActive: nextActive),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 312.w,
          child: ColoredBox(
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md.w,
                    AppSpacing.md.h,
                    AppSpacing.md.w,
                    AppSpacing.sm.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'สมาชิก',
                              style: AppTypography.displayTitle,
                            ),
                          ),
                          CommonButton(
                            label: 'เพิ่ม',
                            expand: false,
                            onPressed: () =>
                                showMemberFormDialog(context: context),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '${state.members.length} คน',
                        style: AppTypography.bodyS,
                      ),
                      SizedBox(height: AppSpacing.sm.h),
                      CommonSearchBar(
                        controller: searchController,
                        hintText: 'ค้นหาชื่อ / เบอร์ / รหัส',
                        onChanged: onSearchChanged,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: state.members.isEmpty
                      ? const Center(child: Text('ไม่พบสมาชิก'))
                      : ListView.builder(
                          padding: EdgeInsets.only(bottom: AppSpacing.md.h),
                          itemCount: state.members.length,
                          itemBuilder: (context, index) {
                            final member = state.members[index];
                            return MemberListTile(
                              member: member,
                              selected: member.id == state.selectedId,
                              onTap: () => context.read<MembersBloc>().add(
                                MemberSelected(member.id),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: state.dashboardLoading
              ? const Center(child: CircularProgressIndicator())
              : state.dashboardError != null
              ? Center(child: Text(state.dashboardError!))
              : state.dashboard == null
              ? const Center(child: Text('เลือกสมาชิกเพื่อดูแดชบอร์ด'))
              : MemberDashboardPanel(
                  dashboard: state.dashboard!,
                  onEdit: () => showMemberFormDialog(
                    context: context,
                    member: state.dashboard!.member,
                  ),
                  onToggleActive: () =>
                      _toggleActive(context, state.dashboard!.member),
                ),
        ),
      ],
    );
  }
}
