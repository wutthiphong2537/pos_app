import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:authentication/authentication.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

/// Email/password sign-in that sync uses for Firestore / Storage rules.
class CloudAccountCard extends StatefulWidget {
  const CloudAccountCard({super.key, required this.onSignedIn});

  final VoidCallback onSignedIn;

  @override
  State<CloudAccountCard> createState() => _CloudAccountCardState();
}

class _CloudAccountCardState extends State<CloudAccountCard> {
  late final CloudAccountService _accountService;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _accountService = GetIt.I<CloudAccountService>();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      await _accountService.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      _passwordController.clear();
      widget.onSignedIn();
    } on CloudAccountException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _isBusy = true);
    await GetIt.I<AuthRepository>().signOut();
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CloudAccount?>(
      stream: _accountService.accountStream,
      initialData: _accountService.currentAccount,
      builder: (context, snapshot) {
        final account = snapshot.data;
        return CommonCard(
          child: account == null ? _buildForm() : _buildSignedIn(account),
        );
      },
    );
  }

  Widget _buildSignedIn(CloudAccount account) {
    return Row(
      children: [
        Icon(
          Icons.verified_user_outlined,
          color: AppColors.successDark,
          size: 28.w,
        ),
        SizedBox(width: AppSpacing.md.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('บัญชีคลาวด์', style: AppTypography.headingH4),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                account.displayName,
                style: AppTypography.bodyM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                account.email,
                style: AppTypography.bodyM.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
        CommonButton(
          label: 'ออกจากระบบ',
          expand: false,
          variant: CommonButtonVariant.secondary,
          isLoading: _isBusy,
          onPressed: _isBusy ? null : () => unawaited(_signOut()),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('เข้าสู่ระบบบัญชีคลาวด์', style: AppTypography.headingH4),
        SizedBox(height: AppSpacing.xs.h),
        Text(
          'ใช้บัญชีผู้จัดการ (อีเมลเดียวกับเว็บ) — เข้าสู่ระบบครั้งเดียวต่อเครื่อง',
          style: AppTypography.bodyM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: AppSpacing.md.h),
        CommonTextField(
          controller: _emailController,
          label: 'อีเมล',
          hintText: 'manager@shop.com',
          enabled: !_isBusy,
          onChanged: (_) => setState(() => _errorMessage = null),
        ),
        SizedBox(height: AppSpacing.sm.h),
        CommonTextField(
          controller: _passwordController,
          label: 'รหัสผ่าน',
          obscureText: true,
          enabled: !_isBusy,
          onChanged: (_) => setState(() => _errorMessage = null),
        ),
        if (_errorMessage != null) ...[
          SizedBox(height: AppSpacing.sm.h),
          Text(
            _errorMessage!,
            style: AppTypography.bodyM.copyWith(color: AppColors.error),
          ),
        ],
        SizedBox(height: AppSpacing.md.h),
        CommonButton(
          label: 'เข้าสู่ระบบ',
          isLoading: _isBusy,
          onPressed: _isBusy ? null : () => unawaited(_signIn()),
        ),
      ],
    );
  }
}
