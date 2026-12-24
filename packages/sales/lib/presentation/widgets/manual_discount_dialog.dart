import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/manual_discount/manual_discount_engine.dart';

class ManualDiscountDraft {
  const ManualDiscountDraft({
    required this.kind,
    required this.value,
    this.reason,
  });

  final ManualDiscountKind kind;
  final double value;
  final String? reason;
}

class ManualDiscountDialog extends StatefulWidget {
  const ManualDiscountDialog({
    super.key,
    required this.title,
    required this.baseBaht,
    required this.maxBaht,
    required this.requireReason,
    this.initialKind = ManualDiscountKind.amount,
    this.initialValue = 0,
    this.initialReason,
  });

  final String title;
  final double baseBaht;
  final double maxBaht;
  final bool requireReason;
  final ManualDiscountKind initialKind;
  final double initialValue;
  final String? initialReason;

  static Future<ManualDiscountDraft?> show({
    required BuildContext context,
    required String title,
    required double baseBaht,
    required double maxBaht,
    required bool requireReason,
    ManualDiscountKind initialKind = ManualDiscountKind.amount,
    double initialValue = 0,
    String? initialReason,
  }) {
    return showDialog<ManualDiscountDraft>(
      context: context,
      builder: (context) => ManualDiscountDialog(
        title: title,
        baseBaht: baseBaht,
        maxBaht: maxBaht,
        requireReason: requireReason,
        initialKind: initialKind == ManualDiscountKind.none
            ? ManualDiscountKind.amount
            : initialKind,
        initialValue: initialValue,
        initialReason: initialReason,
      ),
    );
  }

  @override
  State<ManualDiscountDialog> createState() => _ManualDiscountDialogState();
}

class _ManualDiscountDialogState extends State<ManualDiscountDialog> {
  late ManualDiscountKind _kind;
  late final TextEditingController _valueController;
  late final TextEditingController _reasonController;
  late String _preset;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind;
    _valueController = TextEditingController(
      text: widget.initialValue > 0 ? widget.initialValue.toString() : '',
    );
    final reason = widget.initialReason?.trim() ?? '';
    _preset = kManualDiscountReasonPresets.contains(reason)
        ? reason
        : (reason.isEmpty ? kManualDiscountReasonPresets.first : 'อื่นๆ');
    _reasonController = TextEditingController(
      text: _preset == 'อื่นๆ' ? reason : '',
    );
  }

  @override
  void dispose() {
    _valueController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  String get _reason {
    if (_preset == 'อื่นๆ') return _reasonController.text.trim();
    return _preset;
  }

  void _submit() {
    final parsed = double.tryParse(_valueController.text.trim());
    if (parsed == null || parsed <= 0) {
      setState(() => _errorMessage = 'กรุณาระบุส่วนลดที่มากกว่า 0');
      return;
    }
    if (_kind == ManualDiscountKind.percent && parsed > 100) {
      setState(() => _errorMessage = 'เปอร์เซ็นต์ต้องไม่เกิน 100');
      return;
    }
    final discountBaht = manualDiscountBaht(
      kind: _kind,
      value: parsed,
      baseBaht: widget.baseBaht,
    );
    if (discountBaht > widget.maxBaht + 0.0001) {
      setState(
        () => _errorMessage =
            'ส่วนลดเกินวงเงิน สูงสุด ${widget.maxBaht.toStringAsFixed(2)} ฿',
      );
      return;
    }
    if (widget.requireReason && _reason.isEmpty) {
      setState(() => _errorMessage = 'กรุณาระบุเหตุผล');
      return;
    }
    Navigator.of(
      context,
    ).pop(ManualDiscountDraft(kind: _kind, value: parsed, reason: _reason));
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
                widget.title,
                style: AppTypography.headingH3,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                'ยอดก่อนลด ${widget.baseBaht.toStringAsFixed(2)} ฿ · สูงสุด ${widget.maxBaht.toStringAsFixed(2)} ฿',
                style: AppTypography.captionM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.md.h),
              Row(
                children: [
                  Expanded(
                    child: CommonButton(
                      label: 'บาท',
                      variant: _kind == ManualDiscountKind.amount
                          ? CommonButtonVariant.primary
                          : CommonButtonVariant.secondary,
                      onPressed: () =>
                          setState(() => _kind = ManualDiscountKind.amount),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: CommonButton(
                      label: '%',
                      variant: _kind == ManualDiscountKind.percent
                          ? CommonButtonVariant.primary
                          : CommonButtonVariant.secondary,
                      onPressed: () =>
                          setState(() => _kind = ManualDiscountKind.percent),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md.h),
              CommonTextField(
                controller: _valueController,
                label: _kind == ManualDiscountKind.percent
                    ? 'ส่วนลด (%)'
                    : 'ส่วนลด (บาท)',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    if (newValue.text.isEmpty) return newValue;
                    if (RegExp(r'^\d*\.?\d{0,2}$').hasMatch(newValue.text)) {
                      return newValue;
                    }
                    return oldValue;
                  }),
                ],
                onChanged: (_) => setState(() => _errorMessage = null),
              ),
              SizedBox(height: AppSpacing.md.h),
              Wrap(
                spacing: AppSpacing.xs.w,
                runSpacing: AppSpacing.xs.h,
                children: [
                  for (final preset in kManualDiscountReasonPresets)
                    ChoiceChip(
                      label: Text(preset),
                      selected: _preset == preset,
                      onSelected: (_) => setState(() => _preset = preset),
                    ),
                ],
              ),
              if (_preset == 'อื่นๆ') ...[
                SizedBox(height: AppSpacing.sm.h),
                CommonTextField(
                  controller: _reasonController,
                  label: widget.requireReason ? 'เหตุผล' : 'เหตุผล (ถ้ามี)',
                  onChanged: (_) => setState(() => _errorMessage = null),
                ),
              ],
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
                      label: 'ล้างส่วนลด',
                      variant: CommonButtonVariant.tertiary,
                      onPressed: () => Navigator.of(context).pop(
                        const ManualDiscountDraft(
                          kind: ManualDiscountKind.none,
                          value: 0,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: CommonButton(
                      label: 'ยกเลิก',
                      variant: CommonButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: CommonButton(label: 'ใช้ส่วนลด', onPressed: _submit),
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
