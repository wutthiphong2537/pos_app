import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../domain/repositories/manual_discount_repository.dart';

class ManagerApprovalDialog extends StatefulWidget {
  const ManagerApprovalDialog({super.key});

  static Future<ManualDiscountApproval?> show(BuildContext context) {
    return showDialog<ManualDiscountApproval>(
      context: context,
      builder: (context) => const ManagerApprovalDialog(),
    );
  }

  @override
  State<ManagerApprovalDialog> createState() => _ManagerApprovalDialogState();
}

class _ManagerApprovalDialogState extends State<ManagerApprovalDialog> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final approval = await GetIt.I<ManualDiscountRepository>().verifyManager(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(approval);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = error is ApiException ? error.message : '$error';
      });
    }
  }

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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ผู้จัดการอนุมัติส่วนลด',
                style: AppTypography.headingH3,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.sm.h),
              Text(
                'ส่วนลดเกินวงเงินแคชเชียร์ ต้องใช้บัญชีผู้จัดการ — เซสชันแคชเชียร์ยังอยู่',
                style: AppTypography.captionM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.lg.h),
              CommonTextField(
                controller: _emailController,
                label: 'อีเมลผู้จัดการ',
                enabled: !_submitting,
              ),
              SizedBox(height: AppSpacing.sm.h),
              CommonTextField(
                controller: _passwordController,
                label: 'รหัสผ่าน',
                obscureText: true,
                enabled: !_submitting,
              ),
              if (_errorMessage != null) ...[
                SizedBox(height: AppSpacing.sm.h),
                Text(
                  _errorMessage!,
                  style: AppTypography.captionM.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
              SizedBox(height: AppSpacing.lg.h),
              Row(
                children: [
                  Expanded(
                    child: CommonButton(
                      label: 'ยกเลิก',
                      variant: CommonButtonVariant.secondary,
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: CommonButton(
                      label: 'อนุมัติ',
                      isLoading: _submitting,
                      onPressed: _submitting ? null : _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
