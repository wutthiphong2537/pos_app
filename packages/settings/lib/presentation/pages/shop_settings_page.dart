import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../widgets/loyalty_settings_body.dart';
import '../widgets/manual_discount_settings_body.dart';
import '../widgets/settings_section_card.dart';
import '../widgets/store_settings_body.dart';

class ShopSettingsPage extends StatefulWidget {
  const ShopSettingsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ShopSettingsPage()));
  }

  @override
  State<ShopSettingsPage> createState() => _ShopSettingsPageState();
}

class _ShopSettingsPageState extends State<ShopSettingsPage> {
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

  @override
  Widget build(BuildContext context) {
    final isManager =
        _session != null && StaffPermissions.isManager(_session!.role);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('ร้านค้า'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(AppSpacing.xl.w),
        children: [
          const SettingsSectionCard(
            icon: Icons.storefront_outlined,
            title: 'ข้อมูลร้าน',
            description:
                'ชื่อ ที่อยู่ เบอร์ เลขผู้เสียภาษี — ใช้บนใบเสร็จ/ป้าย',
            child: StoreSettingsBody(),
          ),
          if (isManager) ...[
            SizedBox(height: AppSpacing.lg.h),
            const SettingsSectionCard(
              icon: Icons.loyalty_outlined,
              title: 'แต้มสมาชิก',
              description:
                  'กติกาสะสมและใช้แต้ม (บันทึกแล้วส่งขึ้น Firebase ทันที)',
              child: LoyaltySettingsBody(),
            ),
            SizedBox(height: AppSpacing.lg.h),
            const SettingsSectionCard(
              icon: Icons.percent_outlined,
              title: 'แคชเชียร์ลดมือ',
              description:
                  'วงเงินลดรายชิ้น/ท้ายบิล/รวมต่อบิล — ใส่เกินวงเงินไม่ได้ทุกระดับผู้ใช้ (บันทึกแล้วส่งขึ้น Firebase ทันที)',
              child: ManualDiscountSettingsBody(),
            ),
          ],
        ],
      ),
    );
  }
}
