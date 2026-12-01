import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:settings/settings.dart';

import '../widgets/sync_status_indicator.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _NavDestination {
  const _NavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.branchIndex,
    this.managerOnly = false,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int branchIndex;
  final bool managerOnly;
}

class _ShellPageState extends State<ShellPage> {
  StaffSession? _session;

  static const _allDestinations = <_NavDestination>[
    _NavDestination(
      icon: Icons.point_of_sale_outlined,
      selectedIcon: Icons.point_of_sale,
      label: 'Sales',
      branchIndex: 0,
    ),
    _NavDestination(
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
      label: 'Products',
      branchIndex: 1,
    ),
    _NavDestination(
      icon: Icons.warehouse_outlined,
      selectedIcon: Icons.warehouse,
      label: 'Inventory',
      branchIndex: 2,
      managerOnly: true,
    ),
    _NavDestination(
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
      label: 'Reports',
      branchIndex: 3,
    ),
    _NavDestination(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: 'Settings',
      branchIndex: 4,
    ),
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_loadSession());
  }

  Future<void> _loadSession() async {
    final session = await GetIt.I<GetStaffSessionUseCase>().call();
    if (!mounted) {
      return;
    }
    setState(() => _session = session);
  }

  List<_NavDestination> get _visibleDestinations {
    final isManager =
        _session != null && StaffPermissions.isManager(_session!.role);

    return _allDestinations
        .where((destination) => !destination.managerOnly || isManager)
        .toList();
  }

  int _selectedRailIndex(int shellIndex) {
    final destinations = _visibleDestinations;
    for (var i = 0; i < destinations.length; i++) {
      if (destinations[i].branchIndex == shellIndex) {
        return i;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final destinations = _visibleDestinations;
    final selectedIndex =
        _selectedRailIndex(widget.navigationShell.currentIndex);

    return BlocProvider(
      create: (_) => GetIt.I<AppUpdateBloc>()
        ..add(const AppUpdateCheckRequested(silent: true)),
      child: MultiBlocListener(
        listeners: [
          BlocListener<AppUpdateBloc, AppUpdateState>(
            listenWhen: appUpdateAvailableListenWhen,
            listener: (context, state) {
              unawaited(showAppUpdateDialog(context));
            },
          ),
          BlocListener<AppUpdateBloc, AppUpdateState>(
            listenWhen: appUpdateFailureListenWhen,
            listener: (context, state) {
              if (state is AppUpdateFailure) {
                unawaited(showAppUpdateFailureDialog(context, state.message));
              }
            },
          ),
        ],
        child: AppUpdateBusyOverlay(
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: Row(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: NavigationRail(
                        selectedIndex: selectedIndex,
                        onDestinationSelected: (index) {
                          final branchIndex = destinations[index].branchIndex;
                          widget.navigationShell.goBranch(
                            branchIndex,
                            initialLocation: branchIndex ==
                                widget.navigationShell.currentIndex,
                          );
                        },
                        backgroundColor: AppColors.surface,
                        indicatorColor: AppColors.highlightLightest,
                        labelType: NavigationRailLabelType.all,
                        destinations: [
                          for (final destination in destinations)
                            NavigationRailDestination(
                              icon: Icon(
                                destination.icon,
                                color: AppColors.onSurfaceVariant,
                              ),
                              selectedIcon: Icon(
                                destination.selectedIcon,
                                color: AppColors.primary,
                              ),
                              label: Text(
                                destination.label,
                                style: AppTypography.captionM,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.lg.h),
                      child: const SyncStatusIndicator(),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: widget.navigationShell),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
