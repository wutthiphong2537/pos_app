import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

/// Read-only card for the staff account on Firebase [PosFirebase.projectId].
class CloudAccountCard extends StatefulWidget {
  const CloudAccountCard({super.key});

  @override
  State<CloudAccountCard> createState() => _CloudAccountCardState();
}

class _CloudAccountCardState extends State<CloudAccountCard> {
  late final CloudAccountService _accountService;
  late final Future<CloudAccount?> _restoreFuture;

  @override
  void initState() {
    super.initState();
    _accountService = GetIt.I<CloudAccountService>();
    _restoreFuture = _accountService.restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    final projectId = PosFirebase.currentProjectId;
    if (projectId != null && projectId != PosFirebase.projectId) {
      return CommonCard(child: _buildWrongProject(projectId));
    }

    if (!FirebaseInitializer.isAvailable) {
      return CommonCard(child: _buildDisconnected(firebaseReady: false));
    }

    return FutureBuilder<CloudAccount?>(
      future: _restoreFuture,
      builder: (context, restoreSnapshot) {
        return StreamBuilder<CloudAccount?>(
          stream: _accountService.accountStream,
          initialData: restoreSnapshot.data ?? _accountService.currentAccount,
          builder: (context, snapshot) {
            final account = snapshot.data;
            return CommonCard(
              child: account == null
                  ? _buildDisconnected()
                  : _buildConnected(account),
            );
          },
        );
      },
    );
  }

  Widget _buildConnected(CloudAccount account) {
    final roleLabel = StaffPermissions.isManager(account.role)
        ? 'ผู้จัดการ'
        : 'แคชเชียร์';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                'เชื่อมต่อ · ${PosFirebase.projectId}',
                style: AppTypography.captionM.copyWith(
                  color: AppColors.successDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: AppSpacing.sm.h),
              Text(account.displayName, style: AppTypography.headingH3),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                account.email,
                style: AppTypography.bodyM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                roleLabel,
                style: AppTypography.bodyS.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDisconnected({bool firebaseReady = true}) {
    return Row(
      children: [
        Icon(
          Icons.cloud_off_outlined,
          color: AppColors.onSurfaceVariant,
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
                'โปรเจกต์ ${PosFirebase.projectId}',
                style: AppTypography.captionM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                firebaseReady
                    ? 'ยังไม่ได้เชื่อมต่อ — เข้าสู่ระบบที่หน้า login'
                    : 'ยังเชื่อมต่อ Firebase ไม่ได้ — ตรวจ google-services / config',
                style: AppTypography.bodyM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWrongProject(String actualProjectId) {
    return Row(
      children: [
        Icon(Icons.error_outline, color: AppColors.error, size: 28.w),
        SizedBox(width: AppSpacing.md.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('บัญชีคลาวด์', style: AppTypography.headingH4),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                'ต้องใช้โปรเจกต์ ${PosFirebase.projectId} เท่านั้น '
                '(ตอนนี้: $actualProjectId)',
                style: AppTypography.bodyM.copyWith(color: AppColors.error),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
