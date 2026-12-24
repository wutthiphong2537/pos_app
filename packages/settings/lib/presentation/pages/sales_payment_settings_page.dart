import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sales/sales.dart';

import '../bloc/payment_settings/payment_settings_bloc.dart';
import '../bloc/payment_settings/payment_settings_event.dart';
import '../widgets/prompt_pay_settings_body.dart';
import '../widgets/settings_section_card.dart';

class SalesPaymentSettingsPage extends StatelessWidget {
  const SalesPaymentSettingsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              GetIt.I<PaymentSettingsBloc>()
                ..add(const PaymentSettingsStarted()),
          child: const SalesPaymentSettingsPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('การขายและการชำระ'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
      ),
      body: const _SalesPaymentSettingsBody(),
    );
  }
}

class _SalesPaymentSettingsBody extends StatefulWidget {
  const _SalesPaymentSettingsBody();

  @override
  State<_SalesPaymentSettingsBody> createState() =>
      _SalesPaymentSettingsBodyState();
}

class _SalesPaymentSettingsBodyState extends State<_SalesPaymentSettingsBody> {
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

    return ListView(
      padding: EdgeInsets.all(AppSpacing.xl.w),
      children: [
        const SettingsSectionCard(
          icon: Icons.qr_code_2_outlined,
          title: 'การชำระเงิน',
          description: 'ตั้งค่าช่องทางรับเงิน PromptPay',
          child: PromptPaySettingsBody(),
        ),
        if (isManager) ...[
          SizedBox(height: AppSpacing.lg.h),
          SettingsSectionCard(
            icon: Icons.receipt_long_outlined,
            title: 'การขาย',
            description: 'ดูและยกเลิกบิล (คืนสต็อก แต้ม และคูปอง)',
            trailing: CommonButton(
              label: 'บิลล่าสุด',
              expand: false,
              onPressed: () => RecentSalesDialog.show(context),
            ),
          ),
        ],
      ],
    );
  }
}
