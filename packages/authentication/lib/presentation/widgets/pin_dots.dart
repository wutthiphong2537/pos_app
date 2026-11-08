import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class PinDots extends StatelessWidget {
  const PinDots({required this.filled, required this.length, super.key});

  final String filled;
  final int length;

  @override
  Widget build(BuildContext context) {
    return Text(
      filled.padRight(length, '○'),
      style: AppTypography.displayTitle.copyWith(
        letterSpacing: 12.sp,
        fontSize: 32.sp,
      ),
    );
  }
}
