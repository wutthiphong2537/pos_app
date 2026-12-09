import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/receipt_settings/receipt_settings_bloc.dart';
import '../bloc/receipt_settings/receipt_settings_event.dart';
import '../bloc/receipt_settings/receipt_settings_state.dart';
import '../widgets/receipt_preview.dart';

class ReceiptSettingsPage extends StatelessWidget {
  const ReceiptSettingsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => GetIt.I<ReceiptSettingsBloc>()
            ..add(const ReceiptSettingsStarted()),
          child: const ReceiptSettingsPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('ตั้งค่าใบเสร็จ'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
      ),
      body: BlocBuilder<ReceiptSettingsBloc, ReceiptSettingsState>(
        builder: (context, state) => switch (state) {
          ReceiptSettingsInitial() => const Center(
              child: CircularProgressIndicator(),
            ),
          ReceiptSettingsFailure(:final message) => Center(
              child: Text(message, style: AppTypography.bodyM),
            ),
          ReceiptSettingsReady() => _ReceiptSettingsBody(state: state),
        },
      ),
    );
  }
}

class _ReceiptSettingsBody extends StatelessWidget {
  const _ReceiptSettingsBody({required this.state});

  final ReceiptSettingsReady state;

  @override
  Widget build(BuildContext context) {
    final layout = state.layout;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: ListView(
            padding: EdgeInsets.all(AppSpacing.xl.w),
            children: [
              Text('ทั่วไป', style: AppTypography.headingH3),
              SizedBox(height: AppSpacing.md.h),
              _Toggle(
                label: 'พิมพ์อัตโนมัติหลังขาย',
                value: layout.autoPrintOnSale,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(autoPrintOnSale: v)),
              ),
              _Toggle(
                label: 'แสดงบาร์โค้ดเลขที่บิล',
                value: layout.showBillBarcode,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(showBillBarcode: v)),
              ),
              _Toggle(
                label: 'แสดงชื่อสินค้าแบบเต็ม',
                value: layout.showFullProductName,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(showFullProductName: v)),
              ),
              _Toggle(
                label: 'แสดงสรุปรายการ',
                value: layout.showItemSummary,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(showItemSummary: v)),
              ),
              _Toggle(
                label: 'แสดงช่องทางชำระ',
                value: layout.showPaymentMethod,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(showPaymentMethod: v)),
              ),
              _Toggle(
                label: 'แสดงเงินทอน',
                value: layout.showChange,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(showChange: v)),
              ),
              _Toggle(
                label: 'ตัดกระดาษ',
                value: layout.cutPaper,
                onChanged: (v) => _patch(context, layout.copyWith(cutPaper: v)),
              ),
              _Toggle(
                label: 'เปิดลิ้นชักเมื่อรับเงินสด',
                value: layout.openDrawerOnCash,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(openDrawerOnCash: v)),
              ),
              SizedBox(height: AppSpacing.lg.h),
              CommonDropdown<int>(
                label: 'จำนวนสำเนา',
                value: layout.copies.clamp(1, 3),
                items: const [
                  CommonDropdownOption(value: 1, label: '1'),
                  CommonDropdownOption(value: 2, label: '2'),
                  CommonDropdownOption(value: 3, label: '3'),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  _patch(context, layout.copyWith(copies: v));
                },
              ),
              SizedBox(height: AppSpacing.lg.h),
              _MultilineField(
                key: const ValueKey('receipt_header'),
                label: 'หัวใบเสร็จ (ข้อความเพิ่ม)',
                value: layout.headerText,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(headerText: v)),
              ),
              SizedBox(height: AppSpacing.md.h),
              _MultilineField(
                key: const ValueKey('receipt_footer'),
                label: 'ท้ายใบเสร็จ',
                value: layout.footerText,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(footerText: v)),
              ),
              SizedBox(height: AppSpacing.md.h),
              _MultilineField(
                key: const ValueKey('receipt_qr'),
                label: 'QR ท้ายใบ (ลิงก์หรือข้อความ)',
                value: layout.qrPayload,
                maxLines: 1,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(qrPayload: v)),
              ),
              SizedBox(height: AppSpacing.xl.h),
              Text('ข้อความ', style: AppTypography.headingH3),
              SizedBox(height: AppSpacing.md.h),
              ...ReceiptLayout.defaultLabels.entries.map(
                (e) => Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
                  child: _MultilineField(
                    key: ValueKey('receipt_label_${e.key}'),
                    label: e.key,
                    value: layout.label(e.key),
                    maxLines: 1,
                    onChanged: (v) => context.read<ReceiptSettingsBloc>().add(
                          ReceiptSettingsLabelChanged(key: e.key, value: v),
                        ),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.xl.h),
              Text('ขนาด', style: AppTypography.headingH3),
              SizedBox(height: AppSpacing.md.h),
              _ScaleSlider(
                label: 'หัวใบเสร็จ',
                value: layout.headerFontScale,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(headerFontScale: v)),
              ),
              _ScaleSlider(
                label: 'รายการสินค้า',
                value: layout.itemFontScale,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(itemFontScale: v)),
              ),
              _ScaleSlider(
                label: 'ยอดรวม',
                value: layout.totalFontScale,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(totalFontScale: v)),
              ),
              _ScaleSlider(
                label: 'ท้ายใบเสร็จ',
                value: layout.footerFontScale,
                onChanged: (v) =>
                    _patch(context, layout.copyWith(footerFontScale: v)),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'ช่องไฟท้ายใบ (${layout.bottomFeedPx} px)',
                  style: AppTypography.bodyM,
                ),
                subtitle: Slider(
                  value: layout.bottomFeedPx.toDouble().clamp(24, 200),
                  min: 24,
                  max: 200,
                  divisions: 22,
                  onChanged: (v) => _patch(
                    context,
                    layout.copyWith(bottomFeedPx: v.round()),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.xl.h),
              Wrap(
                spacing: AppSpacing.md.w,
                runSpacing: AppSpacing.sm.h,
                children: [
                  CommonButton(
                    label: 'บันทึก',
                    expand: false,
                    isLoading: state.isSaving,
                    onPressed: state.isSyncing
                        ? null
                        : () => context.read<ReceiptSettingsBloc>().add(
                              const ReceiptSettingsSaved(),
                            ),
                  ),
                  CommonButton(
                    label: 'Sync จาก Firebase',
                    expand: false,
                    variant: CommonButtonVariant.secondary,
                    isLoading: state.isSyncing,
                    onPressed: state.isSaving || state.isPrinting
                        ? null
                        : () => context.read<ReceiptSettingsBloc>().add(
                              const ReceiptSettingsSyncFromFirebaseRequested(),
                            ),
                  ),
                  CommonButton(
                    label: 'พิมพ์ทดสอบ',
                    expand: false,
                    variant: CommonButtonVariant.secondary,
                    isLoading: state.isPrinting,
                    onPressed: state.isSyncing
                        ? null
                        : () => context.read<ReceiptSettingsBloc>().add(
                              const ReceiptSettingsTestPrintRequested(),
                            ),
                  ),
                  CommonButton(
                    label: 'ค่าเริ่มต้น',
                    expand: false,
                    variant: CommonButtonVariant.secondary,
                    onPressed: state.isSyncing
                        ? null
                        : () => context.read<ReceiptSettingsBloc>().add(
                              const ReceiptSettingsResetDefaults(),
                            ),
                  ),
                ],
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
              if (state.dirty)
                Text(
                  'มีการแก้ไขที่ยังไม่บันทึก — Sync จะทับด้วยค่าจาก Firebase',
                  style: AppTypography.captionM.copyWith(
                    color: AppColors.highlightDarkest,
                  ),
                ),
            ],
          ),
        ),
        Container(
          width: 320,
          color: AppColors.surface,
          padding: EdgeInsets.all(AppSpacing.lg.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ตัวอย่าง', style: AppTypography.headingH3),
              Text(
                'กระดาษ ${state.paperWidthMm} mm',
                style: AppTypography.captionM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppSpacing.md.h),
              Expanded(
                child: SingleChildScrollView(
                  child: ReceiptPreview(
                    store: state.store,
                    layout: layout,
                    paperWidthMm: state.paperWidthMm,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _patch(BuildContext context, ReceiptLayout layout) {
    context
        .read<ReceiptSettingsBloc>()
        .add(ReceiptSettingsLayoutChanged(layout));
  }
}

class _MultilineField extends StatefulWidget {
  const _MultilineField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.maxLines = 2,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final int maxLines;

  @override
  State<_MultilineField> createState() => _MultilineFieldState();
}

class _MultilineFieldState extends State<_MultilineField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant _MultilineField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync only from external resets (e.g. ค่าเริ่มต้น) — never while typing.
    if (widget.value != oldWidget.value &&
        widget.value != _controller.text &&
        !_focusNode.hasFocus) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTypography.captionM),
        SizedBox(height: AppSpacing.xs.h),
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          maxLines: widget.maxLines,
          onChanged: widget.onChanged,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: AppTypography.bodyM),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _ScaleSlider extends StatelessWidget {
  const _ScaleSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        '$label (${value.toStringAsFixed(1)}×)',
        style: AppTypography.bodyM,
      ),
      subtitle: Slider(
        value: value.clamp(0.8, 1.8),
        min: 0.8,
        max: 1.8,
        divisions: 10,
        onChanged: onChanged,
      ),
    );
  }
}
