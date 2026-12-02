import 'dart:math' as math;

import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class PinPad extends StatelessWidget {
  const PinPad({
    required this.onDigit,
    required this.onBackspace,
    this.enabled = true,
    this.maxKeySize,
    super.key,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final bool enabled;

  /// Caps key diameter; defaults to 64 logical (scaled).
  final double? maxKeySize;

  static const _keys = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '',
    '0',
    '⌫',
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final preferred = maxKeySize ?? 64.w;
        final gap = AppSpacing.sm.w;
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : preferred * 3 + gap * 2;
        final maxH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : preferred * 4 + gap * 3;

        final byWidth = (maxW - gap * 2) / 3;
        final byHeight = (maxH - gap * 3) / 4;
        final keySize = math
            .min(preferred, math.min(byWidth, byHeight))
            .clamp(44.0, preferred)
            .toDouble();
        final iconSize = (keySize * 0.34).clamp(16.0, 24.0);
        final digitSize = (keySize * 0.34).clamp(16.0, 24.0);
        final padWidth = keySize * 3 + gap * 2;

        return SizedBox(
          width: padWidth,
          height: keySize * 4 + gap * 3,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: gap,
              crossAxisSpacing: gap,
              childAspectRatio: 1,
            ),
            itemCount: _keys.length,
            itemBuilder: (context, index) {
              final key = _keys[index];
              if (key.isEmpty) {
                return const SizedBox.shrink();
              }
              final isBackspace = key == '⌫';
              return _PinKey(
                size: keySize,
                enabled: enabled,
                onPressed: isBackspace ? onBackspace : () => onDigit(key),
                child: isBackspace
                    ? Icon(
                        Icons.backspace_outlined,
                        size: iconSize,
                        color: AppColors.onSurface,
                      )
                    : Text(
                        key,
                        style: AppTypography.headingH3.copyWith(
                          fontSize: digitSize,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              );
            },
          ),
        );
      },
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    required this.size,
    required this.onPressed,
    required this.child,
    required this.enabled,
  });

  final double size;
  final VoidCallback onPressed;
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onPressed : null,
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surface,
            border: Border.all(color: AppColors.outline),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
