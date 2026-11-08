import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class PinPad extends StatelessWidget {
  const PinPad({required this.onDigit, required this.onBackspace, super.key});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossSpacing = AppSpacing.sm.w;
        final mainSpacing = AppSpacing.sm.h;
        final bounded = constraints.maxHeight.isFinite;
        final aspect = bounded
            ? _aspectToFit(
                maxWidth: constraints.maxWidth,
                maxHeight: constraints.maxHeight,
                crossSpacing: crossSpacing,
                mainSpacing: mainSpacing,
              )
            : 1.8;

        return GridView.builder(
          shrinkWrap: !bounded,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: mainSpacing,
            crossAxisSpacing: crossSpacing,
            childAspectRatio: aspect,
          ),
          itemCount: _keys.length,
          itemBuilder: (context, index) {
            final key = _keys[index];
            if (key.isEmpty) {
              return const SizedBox.shrink();
            }

            return OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.zero,
              ),
              onPressed: key == '⌫' ? onBackspace : () => onDigit(key),
              child: Text(
                key,
                style: AppTypography.headingH4.copyWith(fontSize: 18.sp),
              ),
            );
          },
        );
      },
    );
  }

  double _aspectToFit({
    required double maxWidth,
    required double maxHeight,
    required double crossSpacing,
    required double mainSpacing,
  }) {
    final cellWidth = (maxWidth - crossSpacing * 2) / 3;
    final cellHeight = (maxHeight - mainSpacing * 3) / 4;
    if (cellWidth <= 0 || cellHeight <= 0) {
      return 1.8;
    }
    return cellWidth / cellHeight;
  }
}

const _keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'];
