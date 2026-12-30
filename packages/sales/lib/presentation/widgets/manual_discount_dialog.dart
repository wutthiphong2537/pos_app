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
      text: widget.initialValue <= 0
          ? ''
          : widget.initialValue == widget.initialValue.roundToDouble()
          ? widget.initialValue.toInt().toString()
          : widget.initialValue.toString(),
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

  void _setKind(ManualDiscountKind kind) => setState(() {
    _kind = kind;
    _errorMessage = null;
  });

  @override
  Widget build(BuildContext context) {
    final palette = Pastel.of('pink');
    final isPercent = _kind == ManualDiscountKind.percent;
    final parsed = double.tryParse(_valueController.text.trim()) ?? 0;
    final preview = manualDiscountBaht(
      kind: _kind,
      value: parsed,
      baseBaht: widget.baseBaht,
    );
    final overLimit = preview > widget.maxBaht + 0.0001;
    final limit = Pastel.of(overLimit ? 'pink' : 'orange');

    return PastelDialog(
      palette: palette,
      icon: Icons.discount_rounded,
      title: widget.title,
      subtitle: 'ยอดก่อนลด ${widget.baseBaht.toStringAsFixed(2)} ฿',
      trailing: PastelChip(
        label: 'สูงสุด ${widget.maxBaht.toStringAsFixed(2)} ฿',
        background: Colors.white,
        foreground: overLimit ? PastelColors.dangerInk : limit.accentDark,
        border: overLimit ? PastelColors.dangerBorder : limit.slotBorder,
        fontSize: 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(4.r),
            decoration: BoxDecoration(
              color: PastelColors.page,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: PastelColors.border),
            ),
            child: Row(
              spacing: 4.w,
              children: [
                Expanded(
                  child: _KindTab(
                    label: 'ลดเป็นบาท',
                    symbol: '฿',
                    palette: palette,
                    selected: _kind == ManualDiscountKind.amount,
                    onTap: () => _setKind(ManualDiscountKind.amount),
                  ),
                ),
                Expanded(
                  child: _KindTab(
                    label: 'ลดเป็น %',
                    symbol: '%',
                    palette: Pastel.of('purple'),
                    selected: isPercent,
                    onTap: () => _setKind(ManualDiscountKind.percent),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          const _FieldLabel('ส่วนลด'),
          TextField(
            controller: _valueController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
            cursorColor: palette.accentDark,
            style: AppTypography.headingH4.copyWith(
              fontSize: 24.sp,
              height: 1.3,
              color: palette.ink,
            ),
            decoration:
                pastelInputDecoration(
                  palette,
                  hintText: '0',
                  suffixIcon: Padding(
                    padding: EdgeInsets.only(right: 14.w),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isPercent && preview > 0) ...[
                          PastelChip(
                            label: '-${preview.toStringAsFixed(2)} ฿',
                            background: Colors.white,
                            foreground: overLimit
                                ? PastelColors.dangerInk
                                : palette.accentDark,
                            border: palette.slotBorder,
                            fontSize: 12,
                          ),
                          SizedBox(width: 10.w),
                        ],
                        Text(
                          isPercent ? '%' : 'บาท',
                          style: AppTypography.actionM.copyWith(
                            fontSize: 15.sp,
                            height: 1.4,
                            color: palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ).copyWith(
                  hintStyle: AppTypography.headingH4.copyWith(
                    fontSize: 24.sp,
                    height: 1.3,
                    color: PastelColors.disabledInk,
                  ),
                ),
          ),
          SizedBox(height: 14.h),
          _FieldLabel(widget.requireReason ? 'เหตุผล' : 'เหตุผล (ถ้ามี)'),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (var i = 0; i < kManualDiscountReasonPresets.length; i++)
                PastelChoiceChip(
                  label: kManualDiscountReasonPresets[i],
                  palette: Pastel.of(_reasonHues[i % _reasonHues.length]),
                  selected: _preset == kManualDiscountReasonPresets[i],
                  onTap: () => setState(() {
                    _preset = kManualDiscountReasonPresets[i];
                    _errorMessage = null;
                  }),
                ),
            ],
          ),
          if (_preset == 'อื่นๆ') ...[
            SizedBox(height: 10.h),
            TextField(
              controller: _reasonController,
              onChanged: (_) => setState(() => _errorMessage = null),
              cursorColor: palette.accentDark,
              style: AppTypography.bodyM.copyWith(color: PastelColors.ink),
              decoration: pastelInputDecoration(
                Pastel.of('purple'),
                hintText: 'ระบุเหตุผล',
              ),
            ),
          ],
          if (_errorMessage != null) ...[
            SizedBox(height: 12.h),
            PastelErrorBanner(message: _errorMessage!),
          ],
          SizedBox(height: 20.h),
          Row(
            spacing: 8.w,
            children: [
              Expanded(
                child: PastelButton(
                  label: 'ล้างส่วนลด',
                  palette: palette,
                  variant: PastelButtonVariant.danger,
                  onPressed: () => Navigator.of(context).pop(
                    const ManualDiscountDraft(
                      kind: ManualDiscountKind.none,
                      value: 0,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PastelButton(
                  label: 'ยกเลิก',
                  palette: palette,
                  variant: PastelButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                child: PastelButton(
                  label: 'ใช้ส่วนลด',
                  palette: palette,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

const _reasonHues = ['green', 'orange', 'blue', 'purple'];

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 6.h),
    child: Text(
      text,
      style: AppTypography.actionM.copyWith(
        fontSize: 13.sp,
        height: 1.4,
        color: PastelColors.ink,
      ),
    ),
  );
}

class _KindTab extends StatelessWidget {
  const _KindTab({
    required this.label,
    required this.symbol,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String symbol;
  final StampCardPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md.r);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: selected ? Pastel.surface(palette) : null,
            borderRadius: radius,
          ),
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: 44.h,
              foregroundDecoration: selected
                  ? BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(color: palette.accent, width: 2),
                    )
                  : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 26.w,
                    height: 26.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? Pastel.fill(palette) : palette.bgMid,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      symbol,
                      style: AppTypography.headingH4.copyWith(
                        fontSize: 14.sp,
                        height: 1.3,
                        color: selected ? Colors.white : palette.accentDark,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    label,
                    style: AppTypography.actionM.copyWith(
                      fontSize: 14.sp,
                      height: 1.4,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? palette.ink : PastelColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
