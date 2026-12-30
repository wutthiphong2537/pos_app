import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/stamp_card_palette.dart';

/// Neutral and danger tokens that sit beside the pastel hues.
abstract final class PastelColors {
  static const Color page = Color(0xFFF8F6FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFECE8F3);
  static const Color ink = Color(0xFF2A2540);
  static const Color muted = Color(0xFF6B6580);
  static const Color disabledBg = Color(0xFFF1EFF5);
  static const Color disabledInk = Color(0xFFA9A4B8);

  /// Brighter orange fill that still holds white text at 4.5:1.
  static const Color brandFill = Color(0xFFC8500A);
  static const Color dangerBg = Color(0xFFFFE8E8);
  static const Color dangerBorder = Color(0xFFF7BDBD);
  static const Color danger = Color(0xFFD92D20);
  static const Color dangerInk = Color(0xFFB42318);
}

/// Shared pastel lookups and decorations.
abstract final class Pastel {
  static const hues = ['purple', 'blue', 'teal', 'green', 'orange', 'pink'];

  static StampCardPalette of(String hue) => StampCardPalette.of(hue);

  /// Stable hue for an arbitrary key such as a product or category id.
  static StampCardPalette forKey(String key) {
    var hash = 0;
    for (final unit in key.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return of(hues[hash % hues.length]);
  }

  static LinearGradient surface(StampCardPalette palette) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [palette.bgFrom, palette.bgMid, palette.bgTo],
    stops: const [0, 0.5, 1],
  );

  static LinearGradient accent(StampCardPalette palette) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [palette.accentLight, palette.accent],
  );

  /// Fill behind white text or icons on solid buttons.
  static Color fill(StampCardPalette palette) =>
      identical(palette, of('orange'))
      ? PastelColors.brandFill
      : palette.accentDark;

  static List<BoxShadow> shadow(
    StampCardPalette palette, {
    double alpha = 0.14,
    double blur = 16,
    double dy = 6,
  }) => [
    BoxShadow(
      color: palette.accent.withValues(alpha: alpha),
      blurRadius: blur,
      offset: Offset(0, dy),
    ),
  ];
}

/// Gradient card in one pastel hue with soft decorative circles.
class PastelCard extends StatelessWidget {
  const PastelCard({
    required this.palette,
    required this.child,
    this.padding,
    this.radius = AppRadius.xl,
    super.key,
  });

  final StampCardPalette palette;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: Pastel.surface(palette),
        borderRadius: borderRadius,
        boxShadow: Pastel.shadow(palette),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            Positioned(
              top: -34.r,
              right: -30.r,
              child: _Bubble(size: 100.r, alpha: 0.55),
            ),
            Positioned(
              top: 34.r,
              right: 62.r,
              child: _Bubble(size: 40.r, alpha: 0.35),
            ),
            Padding(padding: padding ?? EdgeInsets.all(14.r), child: child),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    ),
  );
}

/// Rounded square holding a white icon on an accent gradient.
class PastelIconTile extends StatelessWidget {
  const PastelIconTile({
    required this.palette,
    required this.icon,
    this.size = 36,
    super.key,
  });

  final StampCardPalette palette;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size.w,
    height: size.w,
    decoration: BoxDecoration(
      gradient: Pastel.accent(palette),
      borderRadius: BorderRadius.circular((size * 0.32).r),
      boxShadow: Pastel.shadow(palette, alpha: 0.25, blur: 8, dy: 3),
    ),
    child: Icon(icon, size: (size * 0.54).sp, color: Colors.white),
  );
}

/// Icon button in a pastel hue. [filled] marks an active or selected state.
/// [danger] overrides the hue for destructive actions.
class PastelIconButton extends StatelessWidget {
  const PastelIconButton({
    required this.icon,
    this.palette,
    this.onPressed,
    this.tooltip,
    this.size = 40,
    this.filled = false,
    this.danger = false,
    this.plain = false,
    super.key,
  });

  final IconData icon;
  final StampCardPalette? palette;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final bool filled;
  final bool danger;

  /// Transparent background with no border.
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final hue = palette ?? Pastel.of('orange');
    final enabled = onPressed != null;
    final Color background;
    final Color foreground;
    Color? border;
    if (!enabled) {
      background = plain ? Colors.transparent : PastelColors.disabledBg;
      foreground = PastelColors.disabledInk;
    } else if (danger) {
      background = plain ? Colors.transparent : PastelColors.dangerBg;
      foreground = PastelColors.dangerInk;
      border = plain ? null : PastelColors.dangerBorder;
    } else if (filled) {
      background = Pastel.fill(hue);
      foreground = Colors.white;
    } else {
      background = plain ? Colors.transparent : hue.slotBg;
      foreground = hue.accentDark;
      border = plain ? null : hue.slotBorder;
    }
    final radius = BorderRadius.circular((size * 0.32).r);
    final button = SizedBox(
      width: size.w,
      height: size.w,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: border == null ? BorderSide.none : BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Icon(icon, size: (size * 0.52).sp, color: foreground),
        ),
      ),
    );
    if (tooltip == null || tooltip!.isEmpty) return button;
    return Tooltip(message: tooltip, child: button);
  }
}

/// Pill-shaped label.
class PastelChip extends StatelessWidget {
  const PastelChip({
    required this.label,
    required this.background,
    required this.foreground,
    this.border,
    this.fontSize = 10,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color? border;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minWidth: (fontSize * 2).w),
    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(999),
      border: border == null ? null : Border.all(color: border!),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: AppTypography.actionM.copyWith(
        fontSize: fontSize.sp,
        height: 1.5,
        color: foreground,
      ),
    ),
  );
}
