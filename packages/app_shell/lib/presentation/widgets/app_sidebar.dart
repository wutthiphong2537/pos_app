import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import 'sync_status_indicator.dart';

class AppSidebarDestination {
  const AppSidebarDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// DreamsPOS-style collapsible sidebar (Figma Sidebar 9:32528).
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    required this.destinations,
    required this.selectedIndex,
    required this.extended,
    required this.onExtendedChanged,
    required this.onDestinationSelected,
    super.key,
  });

  static const double collapsedWidth = 80;
  static const double expandedWidth = 252;
  static const double navIconSize = 18;

  /// Show labels/padding once animated width clears the mid-point.
  static double get _labelRevealWidth => (collapsedWidth + expandedWidth) / 2;

  final List<AppSidebarDestination> destinations;
  final int selectedIndex;
  final bool extended;
  final ValueChanged<bool> onExtendedChanged;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      width: extended ? expandedWidth.w : collapsedWidth.w,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.outline)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showLabels = constraints.maxWidth >= _labelRevealWidth.w;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SidebarHeader(
                showLabels: showLabels,
                onToggle: () => onExtendedChanged(!extended),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    showLabels ? AppSpacing.lg.w : AppSpacing.sm.w,
                    AppSpacing.lg.h,
                    showLabels ? AppSpacing.lg.w : AppSpacing.sm.w,
                    AppSpacing.sm.h,
                  ),
                  children: [
                    for (var i = 0; i < destinations.length; i++) ...[
                      if (i > 0) SizedBox(height: AppSpacing.xs.h),
                      _SidebarItem(
                        destination: destinations[i],
                        selected: i == selectedIndex,
                        showLabel: showLabels,
                        onTap: () => onDestinationSelected(i),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: showLabels ? AppSpacing.md.w : 0,
                  right: showLabels ? AppSpacing.md.w : 0,
                  bottom: AppSpacing.lg.h,
                ),
                child: Align(
                  alignment: showLabels
                      ? Alignment.centerLeft
                      : Alignment.center,
                  child: const SyncStatusIndicator(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader({required this.showLabels, required this.onToggle});

  final bool showLabels;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 65.h,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.outline)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: showLabels ? AppSpacing.md.w : AppSpacing.sm.w,
          ),
          child: showLabels
              ? Row(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 22.w,
                      color: AppColors.brand,
                    ),
                    SizedBox(width: AppSpacing.xs.w),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Mini',
                              style: AppTypography.headingH3.copyWith(
                                color: AppColors.neutralDarkDark,
                                fontSize: 18.sp,
                              ),
                            ),
                            TextSpan(
                              text: 'POS',
                              style: AppTypography.headingH3.copyWith(
                                color: AppColors.brand,
                                fontSize: 14.sp,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                      ),
                    ),
                    IconButton(
                      tooltip: 'ย่อเมนู',
                      onPressed: onToggle,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints.tightFor(
                        width: 32.w,
                        height: 32.w,
                      ),
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        size: 22.w,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                )
              : Center(
                  child: IconButton(
                    tooltip: 'ขยายเมนู',
                    onPressed: onToggle,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(
                      width: 40.w,
                      height: 40.w,
                    ),
                    icon: Icon(
                      Icons.menu_rounded,
                      size: 22.w,
                      color: AppColors.neutralDarkDark,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final AppSidebarDestination destination;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.selectedOnSurface : AppColors.onSurface;
    final icon = selected ? destination.selectedIcon : destination.icon;

    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: showLabel ? AppSpacing.sm.w + AppSpacing.xs.w : 0,
        vertical: AppSpacing.sm.h,
      ),
      decoration: BoxDecoration(
        color: selected ? AppColors.selectedSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: showLabel
          ? Row(
              children: [
                Icon(icon, size: AppSidebar.navIconSize.w, color: color),
                SizedBox(width: AppSpacing.sm.w),
                Expanded(
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: AppTypography.bodyM.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 14.sp,
                      height: 21 / 14,
                      color: color,
                    ),
                  ),
                ),
              ],
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(icon, size: AppSidebar.navIconSize.w, color: color),
              ),
            ),
    );

    final tapTarget = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: child,
      ),
    );

    if (showLabel) {
      return tapTarget;
    }

    return Tooltip(
      message: destination.label,
      waitDuration: const Duration(milliseconds: 400),
      child: tapTarget,
    );
  }
}
