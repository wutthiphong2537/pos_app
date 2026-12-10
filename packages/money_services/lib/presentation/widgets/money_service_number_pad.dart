import 'dart:math' as math;

import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

/// DreamsPOS-styled tablet number pad (white tiles, outline, brand accents).
class MoneyServiceNumberPad extends StatelessWidget {
  const MoneyServiceNumberPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.onClear,
    this.allowDecimal = true,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onClear;
  final bool allowDecimal;
  final bool enabled;

  static const _rows = 4;

  @override
  Widget build(BuildContext context) {
    final keys = [
      ['7', '8', '9'],
      ['4', '5', '6'],
      ['1', '2', '3'],
      [allowDecimal ? '.' : 'C', '0', 'back'],
    ];
    final gap = AppSpacing.sm.w;
    final pad = AppSpacing.md.w;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 320.h;
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 360.w;

        final innerH = math.max(0.0, maxH - pad * 2);
        final innerW = math.max(0.0, maxW - pad * 2);
        final keyH = math.max(40.0, (innerH - gap * (_rows - 1)) / _rows);
        final fontSize = (keyH * 0.32).clamp(14.0, 22.0);
        final iconSize = (keyH * 0.32).clamp(14.0, 22.0);

        return CommonCard(
          padding: EdgeInsets.all(pad),
          child: SizedBox(
            width: innerW,
            height: innerH,
            child: Column(
              children: [
                for (var r = 0; r < keys.length; r++) ...[
                  if (r > 0) SizedBox(height: gap),
                  Expanded(
                    child: Row(
                      children: [
                        for (var c = 0; c < keys[r].length; c++) ...[
                          if (c > 0) SizedBox(width: gap),
                          Expanded(
                            child: switch (keys[r][c]) {
                              'back' => _PadKey(
                                  icon: Icons.backspace_outlined,
                                  variant: _PadKeyVariant.accent,
                                  enabled: enabled,
                                  fontSize: fontSize,
                                  iconSize: iconSize,
                                  onTap: onBackspace,
                                ),
                              'C' => _PadKey(
                                  label: 'C',
                                  variant: _PadKeyVariant.accent,
                                  enabled: enabled,
                                  fontSize: fontSize,
                                  iconSize: iconSize,
                                  onTap: onClear ?? onBackspace,
                                ),
                              final digit => _PadKey(
                                  label: digit,
                                  variant: digit == '.'
                                      ? _PadKeyVariant.muted
                                      : _PadKeyVariant.digit,
                                  enabled: enabled,
                                  fontSize: fontSize,
                                  iconSize: iconSize,
                                  onTap: () => onDigit(digit),
                                ),
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

enum _PadKeyVariant { digit, muted, accent }

class _PadKey extends StatelessWidget {
  const _PadKey({
    this.label,
    this.icon,
    required this.onTap,
    required this.fontSize,
    required this.iconSize,
    this.variant = _PadKeyVariant.digit,
    this.enabled = true,
  }) : assert(label != null || icon != null);

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final _PadKeyVariant variant;
  final bool enabled;
  final double fontSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.sm.r);
    final (bg, fg, border) = switch (variant) {
      _PadKeyVariant.digit => (
          AppColors.surface,
          AppColors.onSurface,
          AppColors.outline,
        ),
      _PadKeyVariant.muted => (
          AppColors.background,
          AppColors.onSurfaceVariant,
          AppColors.outline,
        ),
      _PadKeyVariant.accent => (
          AppColors.selectedSurface,
          AppColors.brand,
          AppColors.highlightLight,
        ),
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: radius,
        splashColor: AppColors.brand.withValues(alpha: 0.14),
        highlightColor: AppColors.brand.withValues(alpha: 0.08),
        child: Ink(
          decoration: BoxDecoration(
            color: enabled ? bg : bg.withValues(alpha: 0.55),
            borderRadius: radius,
            border: Border.all(color: border, width: 1.w),
          ),
          child: Center(
            child: icon != null
                ? Icon(
                    icon,
                    size: iconSize,
                    color: enabled ? fg : fg.withValues(alpha: 0.4),
                  )
                : Text(
                    label!,
                    style: AppTypography.headingH3.copyWith(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      color: enabled ? fg : fg.withValues(alpha: 0.4),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
