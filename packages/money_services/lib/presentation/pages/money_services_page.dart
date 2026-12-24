import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:app_sync/app_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/money_service_type.dart';
import '../../domain/entities/thai_bank.dart';
import '../bloc/confirm_order/money_service_confirm_bloc.dart';
import '../bloc/confirm_order/money_service_confirm_event.dart';
import '../bloc/confirm_order/money_service_confirm_state.dart';
import '../bloc/history/money_service_history_bloc.dart';
import '../bloc/history/money_service_history_event.dart';
import '../bloc/order_form/money_service_form_bloc.dart';
import '../bloc/order_form/money_service_form_event.dart';
import '../bloc/order_form/money_service_form_state.dart';
import '../widgets/bank_picker_dialog.dart';
import '../widgets/money_service_history_panel.dart';
import '../widgets/money_service_number_pad.dart';

enum _PadTarget { principal, feeDiscount, phone, bankAccount, note }

class MoneyServicesPage extends StatefulWidget {
  const MoneyServicesPage({super.key});

  @override
  State<MoneyServicesPage> createState() => _MoneyServicesPageState();
}

class _MoneyServicesPageState extends State<MoneyServicesPage>
    with SingleTickerProviderStateMixin {
  StaffSession? _session;
  late final TabController _modeTabController;

  static final _money = NumberFormat('#,##0.00', 'th_TH');

  @override
  void initState() {
    super.initState();
    _modeTabController = TabController(length: 2, vsync: this);
    unawaited(_loadSession());
  }

  @override
  void dispose() {
    _modeTabController.dispose();
    super.dispose();
  }

  Future<void> _loadSession() async {
    final session = await GetIt.I<GetStaffSessionUseCase>().call();
    if (!mounted) return;
    setState(() => _session = session);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              GetIt.I<MoneyServiceFormBloc>()
                ..add(const MoneyServiceFormStarted()),
        ),
        BlocProvider(create: (_) => GetIt.I<MoneyServiceConfirmBloc>()),
        BlocProvider(
          create: (_) =>
              GetIt.I<MoneyServiceHistoryBloc>()
                ..add(const MoneyServiceHistoryStarted()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<MoneyServiceConfirmBloc, MoneyServiceConfirmState>(
            listenWhen: _confirmListenWhen,
            listener: _onConfirmState,
          ),
        ],
        child: _MoneyServiceSettingsLiveReload(
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('บริการเงิน', style: AppTypography.displayTitle),
                    SizedBox(height: AppSpacing.md.h),
                    Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.sm.r),
                      child: TabBar(
                        controller: _modeTabController,
                        labelColor: AppColors.brand,
                        unselectedLabelColor: AppColors.onSurfaceVariant,
                        indicatorColor: AppColors.brand,
                        indicatorWeight: 3,
                        labelStyle: AppTypography.bodyM.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp,
                        ),
                        unselectedLabelStyle: AppTypography.bodyM.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 16.sp,
                        ),
                        tabs: const [
                          Tab(text: 'สร้างใบ'),
                          Tab(text: 'ประวัติ'),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.md.h),
                    Expanded(
                      child: TabBarView(
                        controller: _modeTabController,
                        children: [
                          BlocBuilder<
                            MoneyServiceFormBloc,
                            MoneyServiceFormState
                          >(
                            builder: (context, state) {
                              return switch (state) {
                                MoneyServiceFormLoading() => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                MoneyServiceFormFailure(:final message) =>
                                  Center(child: Text(message)),
                                MoneyServiceFormReady() =>
                                  _MoneyServiceFormView(
                                    state: state,
                                    session: _session,
                                    moneyFormat: _money,
                                  ),
                              };
                            },
                          ),
                          const MoneyServiceHistoryPanel(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MoneyServiceSettingsLiveReload extends StatefulWidget {
  const _MoneyServiceSettingsLiveReload({required this.child});

  final Widget child;

  @override
  State<_MoneyServiceSettingsLiveReload> createState() =>
      _MoneyServiceSettingsLiveReloadState();
}

class _MoneyServiceSettingsLiveReloadState
    extends State<_MoneyServiceSettingsLiveReload> {
  StreamSubscription<void>? _settingsSub;

  @override
  void initState() {
    super.initState();
    _settingsSub = GetIt.I<SyncService>().settingsChangedStream.listen((_) {
      if (!mounted) return;
      context.read<MoneyServiceFormBloc>().add(
        const MoneyServiceFormSettingsRefreshRequested(),
      );
    });
  }

  @override
  void dispose() {
    unawaited(_settingsSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

bool _confirmListenWhen(
  MoneyServiceConfirmState previous,
  MoneyServiceConfirmState current,
) {
  return current is MoneyServiceConfirmSuccess ||
      current is MoneyServiceConfirmFailure;
}

Future<void> _onConfirmState(
  BuildContext context,
  MoneyServiceConfirmState state,
) async {
  if (state is MoneyServiceConfirmSuccess) {
    await CommonDialog.showWarning(
      context: context,
      title: 'บันทึกแล้ว',
      message:
          'เลขที่ ${state.order.orderNo}\nรวม ${_formatBaht(state.order.totalBaht)} บาท',
      okLabel: 'ตกลง',
    );
    if (!context.mounted) return;
    context.read<MoneyServiceConfirmBloc>().add(
      const MoneyServiceConfirmReset(),
    );
    context.read<MoneyServiceFormBloc>().add(const MoneyServiceFormStarted());
    return;
  }
  if (state is MoneyServiceConfirmFailure) {
    await CommonDialog.showWarning(
      context: context,
      title: 'ไม่สำเร็จ',
      message: state.message,
      okLabel: 'ตกลง',
    );
    if (!context.mounted) return;
    context.read<MoneyServiceConfirmBloc>().add(
      const MoneyServiceConfirmReset(),
    );
  }
}

String _formatBaht(double value) =>
    NumberFormat('#,##0.00', 'th_TH').format(value);

class _MoneyServiceFormView extends StatefulWidget {
  const _MoneyServiceFormView({
    required this.state,
    required this.session,
    required this.moneyFormat,
  });

  final MoneyServiceFormReady state;
  final StaffSession? session;
  final NumberFormat moneyFormat;

  @override
  State<_MoneyServiceFormView> createState() => _MoneyServiceFormViewState();
}

class _MoneyServiceFormViewState extends State<_MoneyServiceFormView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final TextEditingController _principalController;
  late final TextEditingController _feeDiscountController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bankAccountController;
  late final TextEditingController _noteController;
  late final FocusNode _principalFocus;
  late final FocusNode _feeDiscountFocus;
  late final FocusNode _phoneFocus;
  late final FocusNode _bankAccountFocus;
  late final FocusNode _noteFocus;

  _PadTarget _padTarget = _PadTarget.principal;

  static const _tabs = MoneyServiceType.tabOrder;

  @override
  void initState() {
    super.initState();
    final initialIndex = _tabs
        .indexOf(widget.state.selectedType.tab)
        .clamp(0, _tabs.length - 1);
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: initialIndex,
    );
    _tabController.addListener(_onTabChanged);

    _principalController = TextEditingController(
      text: widget.state.principalInput,
    );
    _feeDiscountController = TextEditingController(
      text: widget.state.feeDiscountInput,
    );
    _phoneController = TextEditingController(text: widget.state.phone);
    _bankAccountController = TextEditingController(
      text: widget.state.bankAccountNumber,
    );
    _noteController = TextEditingController(text: widget.state.note);

    _principalFocus = FocusNode()..addListener(_onFocusChanged);
    _feeDiscountFocus = FocusNode()..addListener(_onFocusChanged);
    _phoneFocus = FocusNode()..addListener(_onFocusChanged);
    _bankAccountFocus = FocusNode()..addListener(_onFocusChanged);
    _noteFocus = FocusNode()..addListener(_onFocusChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _principalFocus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(covariant _MoneyServiceFormView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIndex = _tabs.indexOf(widget.state.selectedType.tab);
    if (nextIndex >= 0 &&
        nextIndex != _tabController.index &&
        !_tabController.indexIsChanging) {
      _tabController.animateTo(nextIndex);
    }
    _syncController(_principalController, widget.state.principalInput);
    _syncController(_feeDiscountController, widget.state.feeDiscountInput);
    _syncController(_phoneController, widget.state.phone);
    _syncController(_bankAccountController, widget.state.bankAccountNumber);
    _syncController(_noteController, widget.state.note);

    if (oldWidget.state.selectedType != widget.state.selectedType) {
      _ensurePadTargetValid();
    }
  }

  void _syncController(TextEditingController controller, String value) {
    if (controller.text == value) return;
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _onFocusChanged() {
    final next = _resolvePadTarget();
    if (next == null || next == _padTarget) return;
    setState(() => _padTarget = next);
  }

  _PadTarget? _resolvePadTarget() {
    if (_principalFocus.hasFocus) return _PadTarget.principal;
    if (_feeDiscountFocus.hasFocus) return _PadTarget.feeDiscount;
    if (_phoneFocus.hasFocus) return _PadTarget.phone;
    if (_bankAccountFocus.hasFocus) return _PadTarget.bankAccount;
    if (_noteFocus.hasFocus) return _PadTarget.note;
    return null;
  }

  void _ensurePadTargetValid() {
    final type = widget.state.selectedType;
    final valid = switch (_padTarget) {
      _PadTarget.phone => type == MoneyServiceType.topup,
      _PadTarget.bankAccount => type == MoneyServiceType.transfer,
      _PadTarget.principal || _PadTarget.feeDiscount || _PadTarget.note => true,
    };
    if (valid) return;
    setState(() => _padTarget = _PadTarget.principal);
    _principalFocus.requestFocus();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final tab = _tabs[_tabController.index];
    if (tab == widget.state.selectedType.tab) return;
    context.read<MoneyServiceFormBloc>().add(
      MoneyServiceTypeChanged(tab.defaultType),
    );
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    _principalFocus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _feeDiscountFocus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _phoneFocus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _bankAccountFocus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _noteFocus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _principalController.dispose();
    _feeDiscountController.dispose();
    _phoneController.dispose();
    _bankAccountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  MoneyServiceFormReady get state => widget.state;

  TextEditingController get _activeController => switch (_padTarget) {
    _PadTarget.principal => _principalController,
    _PadTarget.feeDiscount => _feeDiscountController,
    _PadTarget.phone => _phoneController,
    _PadTarget.bankAccount => _bankAccountController,
    _PadTarget.note => _noteController,
  };

  bool get _padAllowsDecimal =>
      _padTarget == _PadTarget.principal ||
      _padTarget == _PadTarget.feeDiscount;

  void _emitActiveField(String value) {
    final bloc = context.read<MoneyServiceFormBloc>();
    switch (_padTarget) {
      case _PadTarget.principal:
        bloc.add(MoneyServicePrincipalChanged(value));
      case _PadTarget.feeDiscount:
        bloc.add(MoneyServiceFeeDiscountChanged(value));
      case _PadTarget.phone:
        bloc.add(MoneyServicePhoneChanged(value));
      case _PadTarget.bankAccount:
        bloc.add(MoneyServiceBankAccountChanged(value));
      case _PadTarget.note:
        bloc.add(MoneyServiceNoteChanged(value));
    }
  }

  void _onPadDigit(String digit) {
    final controller = _activeController;
    final text = controller.text;
    final selection = controller.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;

    if (digit == '.') {
      if (!_padAllowsDecimal) return;
      final before = text.substring(0, start);
      final after = text.substring(end);
      if (before.contains('.') || after.contains('.')) return;
    }

    if (_padTarget == _PadTarget.phone ||
        _padTarget == _PadTarget.bankAccount) {
      if (digit == '.') return;
    }

    final next = text.replaceRange(start, end, digit);
    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + digit.length),
    );
    _emitActiveField(next);
  }

  void _onPadBackspace() {
    final controller = _activeController;
    final text = controller.text;
    if (text.isEmpty) return;
    final selection = controller.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;

    late final String next;
    late final int cursor;
    if (start != end) {
      next = text.replaceRange(start, end, '');
      cursor = start;
    } else if (start == 0) {
      return;
    } else {
      next = text.replaceRange(start - 1, start, '');
      cursor = start - 1;
    }
    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: cursor),
    );
    _emitActiveField(next);
  }

  void _onPadClear() {
    final controller = _activeController;
    if (controller.text.isEmpty) return;
    controller.clear();
    _emitActiveField('');
  }

  @override
  Widget build(BuildContext context) {
    final confirmLoading = context.select<MoneyServiceConfirmBloc, bool>(
      (bloc) => bloc.state is MoneyServiceConfirmLoading,
    );
    final disabled = !state.activeRule.enabled;
    final cashMove = state.selectedType.isCashMove;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm.r),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: AppColors.brand,
            unselectedLabelColor: AppColors.onSurfaceVariant,
            indicatorColor: AppColors.brand,
            indicatorWeight: 3,
            labelStyle: AppTypography.bodyM.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16.sp,
            ),
            unselectedLabelStyle: AppTypography.bodyM.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 16.sp,
            ),
            tabs: [for (final tab in _tabs) Tab(text: tab.label)],
          ),
        ),
        if (cashMove) ...[
          SizedBox(height: AppSpacing.md.h),
          Wrap(
            spacing: AppSpacing.sm.w,
            runSpacing: AppSpacing.sm.h,
            children: [
              for (final type in MoneyServiceTab.cashMove.types)
                ChoiceChip(
                  label: Text(type.shortLabel),
                  selected: state.selectedType == type,
                  onSelected: (_) => context.read<MoneyServiceFormBloc>().add(
                    MoneyServiceTypeChanged(type),
                  ),
                ),
            ],
          ),
        ],
        if (disabled) ...[
          SizedBox(height: AppSpacing.sm.h),
          Text(
            'บริการนี้ปิดอยู่ — เปิดใช้ที่เว็บ ตั้งค่า › บริการเงิน แล้วซิงค์',
            style: AppTypography.bodyS.copyWith(color: AppColors.error),
          ),
        ],
        SizedBox(height: AppSpacing.lg.h),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 520.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CommonTextField(
                          label: 'ยอดเงิน (บาท)',
                          controller: _principalController,
                          focusNode: _principalFocus,
                          readOnly: true,
                          showCursor: true,
                          keyboardType: TextInputType.none,
                          onTap: () =>
                              setState(() => _padTarget = _PadTarget.principal),
                          onChanged: (value) => context
                              .read<MoneyServiceFormBloc>()
                              .add(MoneyServicePrincipalChanged(value)),
                        ),
                        SizedBox(height: AppSpacing.md.h),
                        CommonTextField(
                          label: 'ลดค่าบริการ (บาท)',
                          hintText: '0',
                          controller: _feeDiscountController,
                          focusNode: _feeDiscountFocus,
                          readOnly: true,
                          showCursor: true,
                          keyboardType: TextInputType.none,
                          onTap: () => setState(
                            () => _padTarget = _PadTarget.feeDiscount,
                          ),
                          onChanged: (value) => context
                              .read<MoneyServiceFormBloc>()
                              .add(MoneyServiceFeeDiscountChanged(value)),
                        ),
                        if (state.selectedType == MoneyServiceType.topup) ...[
                          SizedBox(height: AppSpacing.md.h),
                          CommonTextField(
                            label: 'เบอร์โทร',
                            controller: _phoneController,
                            focusNode: _phoneFocus,
                            readOnly: true,
                            showCursor: true,
                            keyboardType: TextInputType.none,
                            onTap: () =>
                                setState(() => _padTarget = _PadTarget.phone),
                            onChanged: (value) => context
                                .read<MoneyServiceFormBloc>()
                                .add(MoneyServicePhoneChanged(value)),
                          ),
                          SizedBox(height: AppSpacing.md.h),
                          CommonDropdown<String>(
                            label: 'ค่ายมือถือ',
                            value: state.carrierId,
                            items: [
                              for (final carrier in state.selectableCarriers)
                                CommonDropdownOption(
                                  value: carrier.id,
                                  label: carrier.name,
                                ),
                            ],
                            onChanged: (value) => context
                                .read<MoneyServiceFormBloc>()
                                .add(MoneyServiceCarrierChanged(value)),
                          ),
                        ],
                        if (state.selectedType ==
                            MoneyServiceType.transfer) ...[
                          SizedBox(height: AppSpacing.md.h),
                          _BankPickerField(
                            bankName: state.bankName,
                            enabled: !disabled,
                            onPick: () => _pickBank(context),
                          ),
                          SizedBox(height: AppSpacing.md.h),
                          CommonTextField(
                            label: 'เลขบัญชี',
                            controller: _bankAccountController,
                            focusNode: _bankAccountFocus,
                            readOnly: true,
                            showCursor: true,
                            keyboardType: TextInputType.none,
                            onTap: () => setState(
                              () => _padTarget = _PadTarget.bankAccount,
                            ),
                            onChanged: (value) => context
                                .read<MoneyServiceFormBloc>()
                                .add(MoneyServiceBankAccountChanged(value)),
                          ),
                        ],
                        SizedBox(height: AppSpacing.md.h),
                        CommonTextField(
                          label: 'หมายเหตุ (ถ้ามี)',
                          controller: _noteController,
                          focusNode: _noteFocus,
                          onTap: () =>
                              setState(() => _padTarget = _PadTarget.note),
                          onChanged: (value) => context
                              .read<MoneyServiceFormBloc>()
                              .add(MoneyServiceNoteChanged(value)),
                        ),
                        SizedBox(height: AppSpacing.lg.h),
                        _SummaryCard(
                          state: state,
                          moneyFormat: widget.moneyFormat,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.xl.w),
              Expanded(
                flex: 4,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth.clamp(0.0, 360.w);
                    return Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: width,
                        height: constraints.maxHeight,
                        child: MoneyServiceNumberPad(
                          allowDecimal: _padAllowsDecimal,
                          enabled: !disabled,
                          onDigit: _onPadDigit,
                          onBackspace: _onPadBackspace,
                          onClear: _onPadClear,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.md.h),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 520.w),
            child: CommonButton(
              label: confirmLoading ? 'กำลังบันทึก…' : 'ยืนยันและพิมพ์สลิป',
              onPressed:
                  state.canSubmit &&
                      widget.session != null &&
                      !confirmLoading &&
                      !disabled
                  ? () => _submit(context)
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickBank(BuildContext context) async {
    final bank = await BankPickerDialog.show(
      context,
      selectedName: state.bankName,
    );
    if (bank == null || !context.mounted) return;
    context.read<MoneyServiceFormBloc>().add(
      MoneyServiceBankNameChanged(bank.nameTh),
    );
  }

  void _submit(BuildContext context) {
    final staff = widget.session!;
    context.read<MoneyServiceConfirmBloc>().add(
      MoneyServiceOrderSubmitted(
        type: state.selectedType,
        principalSatang: state.principalSatang,
        feeDiscountSatang: state.feeDiscountSatang,
        phone: state.selectedType == MoneyServiceType.topup
            ? state.phone
            : null,
        carrierId: state.selectedType == MoneyServiceType.topup
            ? state.carrierId
            : null,
        bankName: state.selectedType == MoneyServiceType.transfer
            ? state.bankName
            : null,
        bankAccountNumber: state.selectedType == MoneyServiceType.transfer
            ? state.bankAccountNumber
            : null,
        note: state.note,
        cashierUid: staff.staffId,
        cashierName: staff.name,
      ),
    );
  }
}

class _BankPickerField extends StatelessWidget {
  const _BankPickerField({
    required this.bankName,
    required this.enabled,
    required this.onPick,
  });

  final String bankName;
  final bool enabled;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final bank = ThaiBank.findByName(bankName);
    final hasValue = bankName.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ธนาคาร',
          style: AppTypography.bodyS.copyWith(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: AppSpacing.xs.h),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.input.r),
          child: InkWell(
            onTap: enabled ? onPick : null,
            borderRadius: BorderRadius.circular(AppRadius.input.r),
            child: Container(
              constraints: BoxConstraints(minHeight: 44.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.input.r),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  if (bank != null) ...[
                    BankLogo(bank: bank, size: 32.w),
                    SizedBox(width: AppSpacing.sm.w),
                  ],
                  Expanded(
                    child: Text(
                      hasValue ? bankName : 'เลือกธนาคาร',
                      style: AppTypography.bodyM.copyWith(
                        color: hasValue
                            ? AppColors.onSurface
                            : AppColors.onSurfaceVariant,
                        fontWeight: hasValue
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.onSurfaceVariant,
                    size: 22.w,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.state, required this.moneyFormat});

  final MoneyServiceFormReady state;
  final NumberFormat moneyFormat;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('สรุปยอด', style: AppTypography.headingH4),
          SizedBox(height: AppSpacing.sm.h),
          _SummaryRow(
            label: 'ยอดหลัก',
            value: moneyFormat.format(state.principalSatang / 100),
          ),
          _SummaryRow(
            label: 'ค่าบริการ',
            value: moneyFormat.format(state.baseFeeSatang / 100),
          ),
          if (state.feeDiscountSatang > 0)
            _SummaryRow(
              label: 'ลดค่าบริการ',
              value: '-${moneyFormat.format(state.feeDiscountSatang / 100)}',
            ),
          if (state.feeDiscountSatang > 0)
            _SummaryRow(
              label: 'ค่าบริการสุทธิ',
              value: moneyFormat.format(state.feeSatang / 100),
            ),
          Divider(height: AppSpacing.lg.h),
          _SummaryRow(
            label: 'ลูกค้าชำระ',
            value: moneyFormat.format(state.totalSatang / 100),
            emphasized: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized ? AppTypography.headingH3 : AppTypography.bodyM;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
