import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:settings/settings.dart';

import '../widgets/app_sidebar.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({required this.navigationShell, super.key});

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
    this.hidden = false,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int branchIndex;
  final bool managerOnly;

  /// Temporarily hide from sidebar while keeping the shell branch/route.
  final bool hidden;
}

class _ShellPageState extends State<ShellPage> {
  StaffSession? _session;
  bool _sidebarExtended = false;

  static const _allDestinations = <_NavDestination>[
    _NavDestination(
      icon: Icons.point_of_sale_outlined,
      selectedIcon: Icons.point_of_sale,
      label: 'Sales',
      branchIndex: 0,
    ),
    _NavDestination(
      icon: Icons.payments_outlined,
      selectedIcon: Icons.payments,
      label: 'Money',
      branchIndex: 1,
    ),
    _NavDestination(
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
      label: 'Products',
      branchIndex: 2,
    ),
    _NavDestination(
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups,
      label: 'Members',
      branchIndex: 3,
    ),
    _NavDestination(
      icon: Icons.warehouse_outlined,
      selectedIcon: Icons.warehouse,
      label: 'Inventory',
      branchIndex: 4,
      managerOnly: true,
      hidden: true,
    ),
    _NavDestination(
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
      label: 'Reports',
      branchIndex: 5,
      hidden: true,
    ),
    _NavDestination(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: 'Settings',
      branchIndex: 6,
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
        .where((destination) => !destination.hidden)
        .where((destination) => !destination.managerOnly || isManager)
        .toList();
  }

  /// Pastel hue of each shell branch.
  String _hueFor(int branchIndex) => switch (branchIndex) {
    0 => 'orange',
    1 => 'green',
    2 => 'blue',
    3 => 'teal',
    4 => 'pink',
    _ => 'purple',
  };

  int _selectedRailIndex(int shellIndex) {
    final destinations = _visibleDestinations;
    for (var i = 0; i < destinations.length; i++) {
      if (destinations[i].branchIndex == shellIndex) {
        return i;
      }
    }
    return 0;
  }

  Future<void> _onRootBack(bool didPop) async {
    if (didPop) return;

    final confirmed = await CommonDialog.showConfirm(
      context: context,
      title: 'ปิดแอป?',
      message: 'ต้องการออกจากแอปหรือไม่',
      cancelLabel: 'ยกเลิก',
      confirmLabel: 'ปิดแอป',
      icon: Icons.logout_rounded,
    );
    if (confirmed == true && mounted) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations = _visibleDestinations;
    final selectedIndex = _selectedRailIndex(
      widget.navigationShell.currentIndex,
    );

    return BlocProvider(
      create: (_) =>
          GetIt.I<AppUpdateBloc>()
            ..add(const AppUpdateCheckRequested(silent: true)),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          unawaited(_onRootBack(didPop));
        },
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
                  AppSidebar(
                    destinations: [
                      for (final destination in destinations)
                        AppSidebarDestination(
                          icon: destination.icon,
                          selectedIcon: destination.selectedIcon,
                          label: destination.label,
                          hue: _hueFor(destination.branchIndex),
                        ),
                    ],
                    selectedIndex: selectedIndex,
                    extended: _sidebarExtended,
                    onExtendedChanged: (extended) {
                      setState(() => _sidebarExtended = extended);
                    },
                    onDestinationSelected: (index) {
                      final branchIndex = destinations[index].branchIndex;
                      widget.navigationShell.goBranch(
                        branchIndex,
                        initialLocation:
                            branchIndex == widget.navigationShell.currentIndex,
                      );
                    },
                  ),
                  Expanded(child: widget.navigationShell),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
