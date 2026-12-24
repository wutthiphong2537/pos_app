import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:authentication/authentication.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sales/sales.dart';

import '../bloc/app_update/app_update_bloc.dart';
import '../bloc/app_update/app_update_event.dart';
import '../bloc/app_update/app_update_state.dart';
import '../widgets/app_update_busy_overlay.dart';
import '../widgets/app_update_dialog.dart';
import '../widgets/app_update_settings_card.dart';
import '../widgets/settings_section_card.dart';
import 'print_settings_page.dart';
import 'sales_payment_settings_page.dart';
import 'shop_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GetIt.I<AppUpdateBloc>()
            ..add(const AppUpdateCheckRequested(silent: true)),
      child: BlocListener<AppUpdateBloc, AppUpdateState>(
        listenWhen: appUpdateFailureListenWhen,
        listener: (context, state) {
          if (state is AppUpdateFailure) {
            unawaited(showAppUpdateFailureDialog(context, state.message));
          }
        },
        child: const AppUpdateBusyOverlay(child: _SettingsHubView()),
      ),
    );
  }
}

class _SettingsHubView extends StatefulWidget {
  const _SettingsHubView();

  @override
  State<_SettingsHubView> createState() => _SettingsHubViewState();
}

class _SettingsHubViewState extends State<_SettingsHubView> {
  StaffSession? _session;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSession());
  }

  Future<void> _loadSession() async {
    final session = await GetIt.I<GetStaffSessionUseCase>().call();
    if (!mounted) return;
    setState(() => _session = session);
  }

  Future<void> _logout(BuildContext context) async {
    await GetIt.I<SignOutUseCase>().execute(const NoParams());
    if (!context.mounted) return;
    context.goToLogin();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final isManager =
        session != null && StaffPermissions.isManager(session.role);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(AppSpacing.xl.w),
          children: [
            Text('ตั้งค่า', style: AppTypography.displayTitle),
            SizedBox(height: AppSpacing.sm.h),
            Text(
              'บัญชีอยู่ด้านบน — หมวดอื่นกดเข้าไปจัดการ',
              style: AppTypography.bodyM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: AppSpacing.xl.h),
            if (session != null) ...[
              SettingsSectionCard(
                icon: Icons.person_outline,
                title: 'บัญชี',
                description: 'ข้อมูลผู้ใช้งานปัจจุบัน',
                trailing: CommonButton(
                  label: 'ออกจากระบบ',
                  expand: false,
                  variant: CommonButtonVariant.secondary,
                  onPressed: () => unawaited(_logout(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(session.name, style: AppTypography.headingH3),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      isManager ? 'ผู้จัดการ' : 'แคชเชียร์',
                      style: AppTypography.bodyM.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.lg.h),
            ],
            const AppUpdateSettingsCard(),
            SizedBox(height: AppSpacing.xl.h),
            Text('หมวดตั้งค่า', style: AppTypography.headingH3),
            SizedBox(height: AppSpacing.md.h),
            SettingsSectionCard(
              icon: Icons.storefront_outlined,
              title: 'ร้านค้า',
              description: 'ข้อมูลร้าน และกติกาแต้มสมาชิก',
              trailing: Icon(
                Icons.chevron_right,
                color: AppColors.onSurfaceVariant,
                size: 24.w,
              ),
              onTap: () => unawaited(ShopSettingsPage.open(context)),
            ),
            SizedBox(height: AppSpacing.lg.h),
            SettingsSectionCard(
              icon: Icons.point_of_sale_outlined,
              title: 'การขายและการชำระ',
              description: 'PromptPay และบิลล่าสุด',
              trailing: Icon(
                Icons.chevron_right,
                color: AppColors.onSurfaceVariant,
                size: 24.w,
              ),
              onTap: () => unawaited(SalesPaymentSettingsPage.open(context)),
            ),
            SizedBox(height: AppSpacing.lg.h),
            SettingsSectionCard(
              icon: Icons.print_outlined,
              title: 'พิมพ์และเอกสาร',
              description: 'เครื่องพิมพ์ ใบเสร็จ และป้ายราคา/ชั้นวาง',
              trailing: Icon(
                Icons.chevron_right,
                color: AppColors.onSurfaceVariant,
                size: 24.w,
              ),
              onTap: () => unawaited(PrintSettingsPage.open(context)),
            ),
            SizedBox(height: AppSpacing.lg.h),
            SettingsSectionCard(
              icon: Icons.confirmation_number_outlined,
              title: 'คูปอง',
              description: 'พิมพ์คูปองเป็นบาร์โค้ดออกเครื่องพิมพ์ใบเสร็จ',
              trailing: Icon(
                Icons.chevron_right,
                color: AppColors.onSurfaceVariant,
                size: 24.w,
              ),
              onTap: () => unawaited(CouponsPrintPage.open(context)),
            ),
          ],
        ),
      ),
    );
  }
}
