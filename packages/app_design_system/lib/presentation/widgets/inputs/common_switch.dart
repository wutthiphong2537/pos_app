import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';

enum CommonSwitchSize { s, m, l }

class CommonSwitch extends StatelessWidget {
  const CommonSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.size = CommonSwitchSize.m,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final CommonSwitchSize size;

  double get _scale => switch (size) {
        CommonSwitchSize.s => 0.75,
        CommonSwitchSize.m => 0.9,
        CommonSwitchSize.l => 1.05,
      };

  double get _height => switch (size) {
        CommonSwitchSize.s => 28.h,
        CommonSwitchSize.m => 34.h,
        CommonSwitchSize.l => 40.h,
      };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: Transform.scale(
        scale: _scale,
        alignment: Alignment.center,
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.onPrimary,
          activeTrackColor: AppColors.primary,
          inactiveThumbColor: AppColors.neutralLightLightest,
          inactiveTrackColor: AppColors.neutralLightDarkest,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
