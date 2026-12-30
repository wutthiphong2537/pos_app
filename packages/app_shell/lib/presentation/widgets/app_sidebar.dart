import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import 'sync_status_indicator.dart';

class AppSidebarDestination {
  const AppSidebarDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.hue = 'orange',
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String hue;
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
  static const double navIconSize = 20;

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
        color: PastelColors.surface,
        border: Border(right: BorderSide(color: PastelColors.border)),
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
                    showLabels ? AppSpacing.md.w : 14.w,
                    AppSpacing.md.h,
                    showLabels ? AppSpacing.md.w : 14.w,
                    AppSpacing.sm.h,
                  ),
                  children: [
                    for (var i = 0; i < destinations.length; i++) ...[
                      if (i > 0) SizedBox(height: AppSpacing.sm.h),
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
          border: Border(bottom: BorderSide(color: PastelColors.border)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: showLabels ? AppSpacing.md.w : AppSpacing.sm.w,
          ),
          child: showLabels
              ? Row(
                  children: [
                    PastelIconTile(
                      palette: Pastel.of('orange'),
                      icon: Icons.shopping_bag_rounded,
                      size: 30,
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Mini',
                              style: AppTypography.headingH3.copyWith(
                                color: PastelColors.ink,
                                fontSize: 18.sp,
                              ),
                            ),
                            TextSpan(
                              text: 'POS',
                              style: AppTypography.headingH3.copyWith(
                                color: Pastel.of('orange').accentDark,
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
                        color: PastelColors.muted,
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
                      color: PastelColors.ink,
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
    final palette = Pastel.of(destination.hue);
    final icon = selected ? destination.selectedIcon : destination.icon;
    final radius = BorderRadius.circular(16.r);

    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: showLabel ? 10.w : 0,
        vertical: showLabel ? 8.h : 14.w,
      ),
      decoration: BoxDecoration(
        gradient: selected ? Pastel.surface(palette) : null,
        color: selected ? null : Colors.transparent,
        borderRadius: radius,
        border: Border.all(
          color: selected ? palette.slotBorder : Colors.transparent,
        ),
      ),
      child: showLabel
          ? Row(
              children: [
                Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    gradient: selected ? Pastel.accent(palette) : null,
                    color: selected ? null : palette.slotBg,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    icon,
                    size: 18.sp,
                    color: selected ? Colors.white : palette.accentDark,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: AppTypography.bodyM.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 14.sp,
                      height: 21 / 14,
                      color: selected ? palette.ink : PastelColors.ink,
                    ),
                  ),
                ),
              ],
            )
          : Center(
              child: Icon(
                icon,
                size: AppSidebar.navIconSize.w,
                color: palette.accentDark,
              ),
            ),
    );

    final tapTarget = Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: radius, child: child),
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
