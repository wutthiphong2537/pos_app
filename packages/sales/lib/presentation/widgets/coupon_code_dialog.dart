import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CouponCodeDialog extends StatefulWidget {
  const CouponCodeDialog({super.key, this.initialCode = ''});

  final String initialCode;

  static Future<String?> show({
    required BuildContext context,
    String initialCode = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => CouponCodeDialog(initialCode: initialCode),
    );
  }

  @override
  State<CouponCodeDialog> createState() => _CouponCodeDialogState();
}

class _CouponCodeDialogState extends State<CouponCodeDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialCode)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSubmit) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final palette = Pastel.of('purple');
    final info = Pastel.of('blue');
    final codeStyle = AppTypography.headingH3.copyWith(
      color: palette.accentDark,
      fontSize: 24.sp,
      height: 1.4,
      fontWeight: FontWeight.w700,
      letterSpacing: 3,
    );

    return PastelDialog(
      palette: palette,
      icon: Icons.confirmation_number_rounded,
      title: 'ใช้คูปอง',
      subtitle: 'สแกนบาร์โค้ดหรือพิมพ์รหัสคูปอง',
      maxWidth: 440,
      showClose: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
              LengthLimitingTextInputFormatter(20),
              TextInputFormatter.withFunction(
                (oldValue, newValue) =>
                    newValue.copyWith(text: newValue.text.toUpperCase()),
              ),
            ],
            cursorColor: palette.accentDark,
            style: codeStyle,
            decoration:
                pastelInputDecoration(
                  palette,
                  hintText: 'NEWYEAR10',
                  prefixIcon: Icon(
                    Icons.qr_code_scanner_rounded,
                    color: palette.accent,
                  ),
                  suffixIcon: _controller.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'ล้างรหัส',
                          onPressed: _controller.clear,
                          icon: const Icon(Icons.cancel_rounded),
                          color: palette.muted,
                        ),
                ).copyWith(
                  hintStyle: codeStyle.copyWith(color: palette.slotBorder),
                  contentPadding: EdgeInsets.symmetric(vertical: 16.h),
                ),
            onSubmitted: (_) => _submit(),
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: info.slotBg,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              border: Border.all(color: info.slotBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.info_rounded, size: 18.sp, color: info.accent),
                SizedBox(width: AppSpacing.sm.w),
                Expanded(
                  child: Text(
                    'ใช้ได้เฉพาะสมาชิก · คิดส่วนลดหลังโปรโมชัน '
                    'ก่อนลดมือและแลกแต้ม',
                    style: AppTypography.bodyS.copyWith(
                      color: info.muted,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            spacing: 10.w,
            children: [
              Expanded(
                child: PastelButton(
                  label: 'ยกเลิก',
                  palette: palette,
                  variant: PastelButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                flex: 2,
                child: PastelButton(
                  label: 'ใช้คูปอง',
                  icon: Icons.check_circle_rounded,
                  palette: palette,
                  onPressed: _canSubmit ? _submit : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
