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
import '../bloc/payment_settings/payment_settings_bloc.dart';
import '../bloc/payment_settings/payment_settings_event.dart';
import '../bloc/payment_settings/payment_settings_state.dart';
import '../bloc/printer_settings/printer_settings_bloc.dart';
import '../bloc/printer_settings/printer_settings_event.dart';
import '../bloc/printer_settings/printer_settings_state.dart';
import '../widgets/app_update_busy_overlay.dart';
import '../widgets/app_update_dialog.dart';
import '../widgets/app_update_settings_card.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              GetIt.I<PrinterSettingsBloc>()
                ..add(const PrinterSettingsStarted()),
        ),
        BlocProvider(
          create: (_) =>
              GetIt.I<PaymentSettingsBloc>()
                ..add(const PaymentSettingsStarted()),
        ),
        BlocProvider(
          create: (_) =>
              GetIt.I<AppUpdateBloc>()
                ..add(const AppUpdateCheckRequested(silent: true)),
        ),
      ],
      child: BlocListener<AppUpdateBloc, AppUpdateState>(
        listenWhen: appUpdateFailureListenWhen,
        listener: (context, state) {
          if (state is AppUpdateFailure) {
            unawaited(showAppUpdateFailureDialog(context, state.message));
          }
        },
        child: const AppUpdateBusyOverlay(child: _SettingsView()),
      ),
    );
  }
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  StaffSession? _session;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSession());
  }

  Future<void> _loadSession() async {
    final session = await GetIt.I<GetStaffSessionUseCase>().call();
    if (!mounted) {
      return;
    }
    setState(() => _session = session);
  }

  Future<void> _logout(BuildContext context) async {
    await GetIt.I<SignOutUseCase>().execute(const NoParams());
    if (!context.mounted) {
      return;
    }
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
            SizedBox(height: AppSpacing.xl.h),
            if (session != null) ...[
              _SettingsCard(
                icon: Icons.person_outline,
                title: 'บัญชี',
                description: 'ข้อมูลผู้ใช้งานปัจจุบัน',
                trailing: CommonButton(
                  label: 'ออกจากระบบ',
                  expand: false,
                  variant: CommonButtonVariant.secondary,
                  onPressed: () => unawaited(_logout(context)),
                ),
                child: Row(
                  children: [
                    Expanded(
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
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.lg.h),
            ],
            if (isManager) ...[
              _SettingsCard(
                icon: Icons.receipt_long_outlined,
                title: 'การขาย',
                description: 'ดูและยกเลิกบิล (คืนสต็อก)',
                trailing: CommonButton(
                  label: 'บิลล่าสุด',
                  expand: false,
                  onPressed: () => RecentSalesDialog.show(context),
                ),
              ),
              SizedBox(height: AppSpacing.lg.h),
            ],
            const _SettingsCard(
              icon: Icons.qr_code_2_outlined,
              title: 'การชำระเงิน',
              description: 'ตั้งค่าช่องทางรับเงิน PromptPay',
              child: _PromptPaySettingsBody(),
            ),
            if (isManager) ...[
              SizedBox(height: AppSpacing.lg.h),
              const _SettingsCard(
                icon: Icons.loyalty_outlined,
                title: 'แต้มสมาชิก',
                description: 'กติกาสะสมและใช้แต้ม (บันทึกแล้วส่งขึ้น Firebase ทันที)',
                child: _LoyaltySettingsBody(),
              ),
            ],
            SizedBox(height: AppSpacing.lg.h),
            _SettingsCard(
              icon: Icons.print_outlined,
              title: 'เครื่องพิมพ์',
              description: 'ใบเสร็จและขนาดกระดาษ',
              child: BlocBuilder<PrinterSettingsBloc, PrinterSettingsState>(
                builder: (context, state) => switch (state) {
                  PrinterSettingsInitial() => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  PrinterSettingsFailure(:final message) => Text(
                    message,
                    style: AppTypography.bodyM.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  PrinterSettingsReady() => _PrinterSettingsBody(state: state),
                },
              ),
            ),
            SizedBox(height: AppSpacing.lg.h),
            const AppUpdateSettingsCard(),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.icon,
    required this.title,
    this.description,
    this.trailing,
    this.child,
  });

  final IconData icon;
  final String title;
  final String? description;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md.r),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22.w),
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.headingH3),
                    if (description != null) ...[
                      SizedBox(height: AppSpacing.xs.h),
                      Text(
                        description!,
                        style: AppTypography.bodyM.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: AppSpacing.md.w),
                trailing!,
              ],
            ],
          ),
          if (child != null) ...[
            SizedBox(height: AppSpacing.lg.h),
            child!,
          ],
        ],
      ),
    );
  }
}

class _PrinterSettingsBody extends StatelessWidget {
  const _PrinterSettingsBody({required this.state});

  final PrinterSettingsReady state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          state.builtInPrinterReady
              ? 'ใช้เครื่องพิมพ์ในตัวของ iMin พิมพ์ใบเสร็จภาษาไทย ตัดกระดาษ และเปิดลิ้นชักเมื่อรับเงินสด เครื่องพิมพ์ Bluetooth ด้านล่างเป็นตัวสำรอง'
              : (state.builtInPrinterMessage ??
                    'ไม่พบเครื่องพิมพ์ในตัว จับคู่เครื่องพิมพ์ Thermal ผ่าน Bluetooth แล้วเลือกจากรายการ'),
          style: AppTypography.bodyM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: AppSpacing.lg.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: CommonDropdown<String?>(
                label: 'เครื่องพิมพ์ Bluetooth (สำรอง)',
                hintText: state.devices.isEmpty
                    ? 'ไม่พบเครื่องพิมพ์'
                    : 'เลือกเครื่องพิมพ์',
                value: state.selectedMacAddress,
                enabled: state.devices.isNotEmpty,
                items: [
                  const CommonDropdownOption<String?>(
                    value: null,
                    label: 'ไม่ใช้เครื่องพิมพ์',
                  ),
                  ...state.devices.map(
                    (device) => CommonDropdownOption<String?>(
                      value: device.macAddress,
                      label: device.name,
                    ),
                  ),
                ],
                onChanged: state.devices.isEmpty
                    ? null
                    : (value) {
                        if (value == null) {
                          context.read<PrinterSettingsBloc>().add(
                            const PrinterSettingsDeviceSelected(
                              macAddress: '',
                              deviceName: '',
                            ),
                          );
                          return;
                        }

                        final device = state.devices.firstWhere(
                          (item) => item.macAddress == value,
                        );
                        context.read<PrinterSettingsBloc>().add(
                          PrinterSettingsDeviceSelected(
                            macAddress: device.macAddress,
                            deviceName: device.name,
                          ),
                        );
                      },
              ),
            ),
            SizedBox(width: AppSpacing.md.w),
            CommonButton(
              label: 'รีเฟรช',
              expand: false,
              variant: CommonButtonVariant.secondary,
              isLoading: state.isRefreshingDevices,
              onPressed: () => context.read<PrinterSettingsBloc>().add(
                const PrinterSettingsDevicesRefreshRequested(),
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.lg.h),
        CommonDropdown<int>(
          label: 'ขนาดกระดาษ',
          value: state.paperWidthMm,
          items: const [
            CommonDropdownOption(value: 58, label: '58 mm'),
            CommonDropdownOption(value: 80, label: '80 mm'),
          ],
          onChanged: (value) {
            if (value == null) {
              return;
            }

            context.read<PrinterSettingsBloc>().add(
              PrinterSettingsPaperWidthChanged(value),
            );
          },
        ),
        SizedBox(height: AppSpacing.lg.h),
        CommonButton(
          label: 'พิมพ์ทดสอบ',
          expand: false,
          isLoading: state.isPrintingTest,
          onPressed: () => context.read<PrinterSettingsBloc>().add(
            const PrinterSettingsTestPrintRequested(),
          ),
        ),
        if (state.message != null) ...[
          SizedBox(height: AppSpacing.md.h),
          Text(
            state.message!,
            style: AppTypography.bodyM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _PromptPaySettingsBody extends StatefulWidget {
  const _PromptPaySettingsBody();

  @override
  State<_PromptPaySettingsBody> createState() => _PromptPaySettingsBodyState();
}

class _PromptPaySettingsBodyState extends State<_PromptPaySettingsBody> {
  final _controller = TextEditingController();
  var _seeded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentSettingsBloc, PaymentSettingsState>(
      listener: (context, state) {
        if (state is PaymentSettingsReady && !_seeded) {
          _controller.text = state.promptPayId;
          _seeded = true;
        }
        if (state is PaymentSettingsReady && state.message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message!)));
        }
      },
      builder: (context, state) {
        final ready = state is PaymentSettingsReady ? state : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'เบอร์โทร 10 หลัก หรือเลขบัตรประชาชน 13 หลัก สำหรับ QR PromptPay',
              style: AppTypography.bodyM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: AppSpacing.lg.h),
            CommonTextField(
              controller: _controller,
              label: 'หมายเลข PromptPay',
              hintText: '0812345678',
              enabled: ready != null && !ready.isSaving,
              onChanged: (value) => context.read<PaymentSettingsBloc>().add(
                PaymentSettingsPromptPayChanged(value),
              ),
            ),
            SizedBox(height: AppSpacing.md.h),
            CommonButton(
              label: 'บันทึก',
              expand: false,
              isLoading: ready?.isSaving ?? false,
              onPressed: ready == null
                  ? null
                  : () => context.read<PaymentSettingsBloc>().add(
                      const PaymentSettingsSaved(),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _LoyaltySettingsBody extends StatefulWidget {
  const _LoyaltySettingsBody();

  @override
  State<_LoyaltySettingsBody> createState() => _LoyaltySettingsBodyState();
}

class _LoyaltySettingsBodyState extends State<_LoyaltySettingsBody> {
  var _earnEnabled = true;
  var _redeemEnabled = true;
  final _earnController = TextEditingController(text: '25');
  final _redeemController = TextEditingController(text: '1');
  var _loading = true;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _earnController.dispose();
    _redeemController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rules = await GetIt.I<CustomerRepository>().getLoyaltyRules();
    if (!mounted) return;
    setState(() {
      _earnEnabled = rules.earnEnabled;
      _redeemEnabled = rules.redeemEnabled;
      _earnController.text = '${rules.earnBahtPerPoint}';
      _redeemController.text = '${rules.redeemBahtPerPoint}';
      _loading = false;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await GetIt.I<CustomerRepository>().saveLoyaltyRules(
        LoyaltyRules(
          earnEnabled: _earnEnabled,
          earnBahtPerPoint: int.tryParse(_earnController.text) ?? 0,
          redeemEnabled: _redeemEnabled,
          redeemBahtPerPoint: int.tryParse(_redeemController.text) ?? 0,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกตั้งค่าแต้มแล้ว และกำลังส่งขึ้น Firebase'),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('เปิดสะสมแต้ม'),
          value: _earnEnabled,
          onChanged: (value) => setState(() => _earnEnabled = value),
        ),
        CommonTextField(
          controller: _earnController,
          label: 'บาทต่อ 1 แต้ม (สะสม)',
          enabled: _earnEnabled && !_saving,
          keyboardType: TextInputType.number,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('เปิดใช้แต้ม'),
          value: _redeemEnabled,
          onChanged: (value) => setState(() => _redeemEnabled = value),
        ),
        CommonTextField(
          controller: _redeemController,
          label: 'มูลค่า 1 แต้มเป็นบาท',
          enabled: _redeemEnabled && !_saving,
          keyboardType: TextInputType.number,
        ),
        SizedBox(height: AppSpacing.md.h),
        CommonButton(
          label: 'บันทึก',
          expand: false,
          isLoading: _saving,
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }
}
