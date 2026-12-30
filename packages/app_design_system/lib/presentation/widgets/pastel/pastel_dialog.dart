import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/stamp_card_palette.dart';
import 'pastel_widgets.dart';

/// Centered dialog with a pastel gradient header and a scrollable body.
class PastelDialog extends StatelessWidget {
  const PastelDialog({
    required this.palette,
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.maxWidth = 460,
    this.showClose = false,
    super.key,
  });

  final StampCardPalette palette;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final double maxWidth;

  /// Shows a close button that dismisses the dialog.
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: PastelColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth.w),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(gradient: Pastel.surface(palette)),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 14.h,
                  ),
                  child: Row(
                    children: [
                      PastelIconTile(palette: palette, icon: icon, size: 40),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headingH3.copyWith(
                                fontSize: 17.sp,
                                height: 1.4,
                                fontWeight: FontWeight.w700,
                                color: palette.ink,
                              ),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                style: AppTypography.bodyS.copyWith(
                                  color: palette.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (trailing != null) ...[
                        SizedBox(width: 8.w),
                        trailing!,
                      ],
                      if (showClose) ...[
                        SizedBox(width: 8.w),
                        Tooltip(
                          message: 'ปิด',
                          child: Material(
                            color: Colors.white.withValues(alpha: 0.8),
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              child: SizedBox.square(
                                dimension: 36.w,
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 20.sp,
                                  color: palette.accentDark,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(18.r),
                child: TextSelectionTheme(
                  data: TextSelectionThemeData(
                    cursorColor: palette.accentDark,
                    selectionColor: palette.slotBorder,
                    selectionHandleColor: palette.accent,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum PastelButtonVariant { primary, secondary, danger }

/// Full-width text button in a pastel hue.
class PastelButton extends StatelessWidget {
  const PastelButton({
    required this.label,
    required this.palette,
    this.onPressed,
    this.icon,
    this.variant = PastelButtonVariant.primary,
    super.key,
  });

  final String label;
  final StampCardPalette palette;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PastelButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final primary = variant == PastelButtonVariant.primary;
    final (background, foreground, border) = !enabled
        ? (PastelColors.disabledBg, PastelColors.disabledInk, null)
        : switch (variant) {
            PastelButtonVariant.primary => (
              Pastel.fill(palette),
              Colors.white,
              null,
            ),
            PastelButtonVariant.secondary => (
              palette.slotBg,
              palette.accentDark,
              palette.slotBorder,
            ),
            PastelButtonVariant.danger => (
              PastelColors.dangerBg,
              PastelColors.dangerInk,
              PastelColors.dangerBorder,
            ),
          };
    final radius = BorderRadius.circular(14.r);
    return Container(
      width: double.infinity,
      height: 48.h,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: primary && enabled
            ? Pastel.shadow(palette, alpha: 0.3, blur: 12, dy: 5)
            : null,
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background,
          disabledForegroundColor: foreground,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: border == null ? BorderSide.none : BorderSide(color: border),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18.sp, color: foreground),
              SizedBox(width: 6.w),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.actionM.copyWith(
                  fontSize: 14.sp,
                  height: 1.4,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Selectable pill, for example one option in a list of reasons.
class PastelChoiceChip extends StatelessWidget {
  const PastelChoiceChip({
    required this.label,
    required this.palette,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final StampCardPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? palette.bgFrom : palette.slotBg,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? palette.accent : palette.slotBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16.sp,
                    color: palette.accentDark,
                  ),
                  SizedBox(width: 5.w),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.bodyS.copyWith(
                      fontSize: 13.sp,
                      height: 1.4,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? palette.ink : palette.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline error message for pastel forms.
class PastelErrorBanner extends StatelessWidget {
  const PastelErrorBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
    decoration: BoxDecoration(
      color: PastelColors.dangerBg,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      border: Border.all(color: PastelColors.dangerBorder),
    ),
    child: Row(
      children: [
        Icon(
          Icons.error_outline_rounded,
          size: 18.sp,
          color: PastelColors.dangerInk,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            message,
            style: AppTypography.bodyS.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: PastelColors.dangerInk,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Input styling that matches [PastelDialog].
InputDecoration pastelInputDecoration(
  StampCardPalette palette, {
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14.r),
    borderSide: BorderSide(color: color, width: width),
  );
  return InputDecoration(
    hintText: hintText,
    hintStyle: AppTypography.bodyM.copyWith(color: PastelColors.disabledInk),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: palette.slotBg,
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
    border: border(palette.slotBorder, 1),
    enabledBorder: border(palette.slotBorder, 1),
    focusedBorder: border(palette.accent, 2),
  );
}
