import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'coupon_campaign_tile.dart';

class CouponCodeDialog extends StatefulWidget {
  const CouponCodeDialog({super.key, this.initialCode = ''});

  final String initialCode;

  static Future<String?> show({
    required BuildContext context,
    String initialCode = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => CouponCodeDialog(initialCode: initialCode),
    );
  }

  @override
  State<CouponCodeDialog> createState() => _CouponCodeDialogState();
}

class _CouponCodeDialogState extends State<CouponCodeDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialCode)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSubmit) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg.r);

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.xl.w),
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 420.w),
        child: ClipRRect(
          borderRadius: radius,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg.w,
                  AppSpacing.md.h,
                  AppSpacing.sm.w,
                  AppSpacing.md.h,
                ),
                color: AppColors.highlightLightest,
                child: Row(
                  children: [
                    CouponIconAvatar(size: 40.w),
                    SizedBox(width: AppSpacing.md.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ใช้คูปอง', style: AppTypography.headingH3),
                          SizedBox(height: 2.h),
                          Text(
                            'สแกนบาร์โค้ดหรือพิมพ์รหัสคูปอง',
                            style: AppTypography.bodyS.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                      color: AppColors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg.w,
                  AppSpacing.lg.h,
                  AppSpacing.lg.w,
                  AppSpacing.md.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp('[A-Za-z0-9]'),
                        ),
                        LengthLimitingTextInputFormatter(20),
                        TextInputFormatter.withFunction(
                          (oldValue, newValue) => newValue.copyWith(
                            text: newValue.text.toUpperCase(),
                          ),
                        ),
                      ],
                      style: AppTypography.headingH3.copyWith(
                        color: AppColors.brand,
                        fontFamily: 'monospace',
                        fontSize: 24.sp,
                        letterSpacing: 3,
                      ),
                      decoration: InputDecoration(
                        hintText: 'NEWYEAR10',
                        hintStyle: AppTypography.headingH3.copyWith(
                          color: AppColors.highlightLight,
                          fontFamily: 'monospace',
                          fontSize: 24.sp,
                          letterSpacing: 3,
                        ),
                        prefixIcon: const Icon(
                          Icons.qr_code_scanner,
                          color: AppColors.brand,
                        ),
                        suffixIcon: _controller.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: _controller.clear,
                                icon: const Icon(Icons.cancel),
                                color: AppColors.onSurfaceVariant,
                              ),
                        filled: true,
                        fillColor: AppColors.neutralLightLight,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: AppSpacing.md.h,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md.r),
                          borderSide: const BorderSide(
                            color: AppColors.outline,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md.r),
                          borderSide: const BorderSide(
                            color: AppColors.brand,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    SizedBox(height: AppSpacing.md.h),
                    Container(
                      padding: EdgeInsets.all(AppSpacing.sm.w + 4.w),
                      decoration: BoxDecoration(
                        color: AppColors.neutralLightLight,
                        borderRadius: BorderRadius.circular(AppRadius.sm.r),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16.sp,
                            color: AppColors.onSurfaceVariant,
                          ),
                          SizedBox(width: AppSpacing.sm.w),
                          Expanded(
                            child: Text(
                              'ใช้ได้เฉพาะสมาชิก · คิดส่วนลดหลังโปรโมชัน '
                              'ก่อนลดมือและแลกแต้ม',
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
              Container(
                padding: EdgeInsets.all(AppSpacing.md.w),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: AppColors.outline.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: CommonButton(
                        label: 'ยกเลิก',
                        variant: CommonButtonVariant.secondary,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    Expanded(
                      flex: 2,
                      child: CommonButton(
                        label: 'ใช้คูปอง',
                        leading: const Icon(
                          Icons.check_circle_outline,
                          size: 18,
                        ),
                        onPressed: _canSubmit ? _submit : null,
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
