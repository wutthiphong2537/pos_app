import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class QuickSettingsDialog extends StatefulWidget {
  const QuickSettingsDialog({super.key});

  static Future<void> show({required BuildContext context}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const QuickSettingsDialog(),
    );
  }

  @override
  State<QuickSettingsDialog> createState() => _QuickSettingsDialogState();
}

class _QuickSettingsDialogState extends State<QuickSettingsDialog> {
  bool _soundEnabled = true;
  bool _scanBeepEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.xl.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 400.w),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 22.sp,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Text(
                    'ตั้งค่าด่วน',
                    style: AppTypography.headingH3,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      size: 20.sp,
                      color: AppColors.onSurfaceVariant,
                    ),
                    tooltip: 'ปิด',
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm.h),
              _SettingToggle(
                icon: Icons.volume_up_outlined,
                label: 'เสียงตอบสนอง',
                value: _soundEnabled,
                onChanged: (value) => setState(() => _soundEnabled = value),
              ),
              SizedBox(height: AppSpacing.xs.h),
              _SettingToggle(
                icon: Icons.qr_code_scanner_outlined,
                label: 'เสียงบี๊บเมื่อสแกน',
                value: _scanBeepEnabled,
                onChanged: (value) => setState(() => _scanBeepEnabled = value),
              ),
              SizedBox(height: AppSpacing.md.h),
              Container(
                padding: EdgeInsets.all(AppSpacing.md.w),
                decoration: BoxDecoration(
                  color: AppColors.neutralLightLight,
                  borderRadius: BorderRadius.circular(AppRadius.sm.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.print_outlined,
                      size: 18.sp,
                      color: AppColors.onSurfaceVariant,
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    Expanded(
                      child: Text(
                        'ตั้งค่าเครื่องพิมพ์ใบเสร็จได้ที่เมนู "ตั้งค่า"',
                        style: AppTypography.captionM.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingToggle extends StatelessWidget {
  const _SettingToggle({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20.sp, color: AppColors.onSurface),
        SizedBox(width: AppSpacing.md.w),
        Expanded(
          child: Text(label, style: AppTypography.bodyM),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.onPrimary,
          activeTrackColor: AppColors.primary,
        ),
      ],
    );
  }
}
