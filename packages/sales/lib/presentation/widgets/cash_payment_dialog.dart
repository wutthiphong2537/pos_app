import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/payment_method.dart';

class CashPaymentResult {
  const CashPaymentResult({
    required this.paymentMethod,
    required this.amountReceived,
  });

  final PaymentMethod paymentMethod;
  final double amountReceived;
}

class CashPaymentDialog extends StatefulWidget {
  const CashPaymentDialog({
    super.key,
    required this.totalAmount,
    this.initialMethod = PaymentMethod.cash,
  });

  final double totalAmount;
  final PaymentMethod initialMethod;

  static Future<CashPaymentResult?> show({
    required BuildContext context,
    required double totalAmount,
    PaymentMethod initialMethod = PaymentMethod.cash,
  }) {
    return showDialog<CashPaymentResult>(
      context: context,
      barrierDismissible: true,
      builder: (context) => CashPaymentDialog(
        totalAmount: totalAmount,
        initialMethod: initialMethod,
      ),
    );
  }

  @override
  State<CashPaymentDialog> createState() => _CashPaymentDialogState();
}

class _CashPaymentDialogState extends State<CashPaymentDialog> {
  late PaymentMethod _method = widget.initialMethod;
  String _input = '';
  String? _errorMessage;

  double? get _cashReceived {
    if (_input.isEmpty) {
      return null;
    }
    return double.tryParse(_input);
  }

  bool get _canSubmit {
    if (_method != PaymentMethod.cash) {
      return true;
    }
    final received = _cashReceived;
    return received != null && received >= widget.totalAmount;
  }

  String get _displayText {
    if (_input.isEmpty) {
      return '0';
    }
    return _input;
  }

  void _appendDigit(String digit) {
    setState(() {
      _errorMessage = null;
      if (digit == '.' && _input.contains('.')) {
        return;
      }
      if (_input == '0' && digit != '.') {
        _input = digit;
        return;
      }
      _input += digit;
    });
  }

  void _backspace() {
    setState(() {
      _errorMessage = null;
      if (_input.isEmpty) {
        return;
      }
      _input = _input.substring(0, _input.length - 1);
    });
  }

  void _addQuickAmount(double amount) {
    setState(() {
      _errorMessage = null;
      final current = _cashReceived ?? 0;
      _input = _formatAmount(current + amount);
    });
  }

  void _setFullAmount() {
    setState(() {
      _errorMessage = null;
      _input = _formatAmount(widget.totalAmount);
    });
  }

  String _formatAmount(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  void _submit() {
    if (_method != PaymentMethod.cash) {
      Navigator.of(context).pop(
        CashPaymentResult(
          paymentMethod: _method,
          amountReceived: widget.totalAmount,
        ),
      );
      return;
    }
    final received = _cashReceived;
    if (received == null) {
      setState(() => _errorMessage = 'กรุณาระบุจำนวนเงิน');
      return;
    }
    if (received < widget.totalAmount) {
      setState(() => _errorMessage = 'เงินที่รับน้อยกว่ายอดชำระ');
      return;
    }
    Navigator.of(context).pop(
      CashPaymentResult(
        paymentMethod: PaymentMethod.cash,
        amountReceived: received,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _methodPalette(_method);
    final received = _cashReceived;
    return Dialog(
      backgroundColor: PastelColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl.w,
        vertical: AppSpacing.md.h,
      ),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 460.w),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DialogHeader(method: _method, totalAmount: widget.totalAmount),
              Padding(
                padding: EdgeInsets.all(AppSpacing.md.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PaymentMethodSelector(
                      selected: _method,
                      onChanged: (method) => setState(() {
                        _method = method;
                        _errorMessage = null;
                      }),
                    ),
                    SizedBox(height: 12.h),
                    if (_method == PaymentMethod.cash) ...[
                      _AmountDisplay(
                        value: _displayText,
                        palette: palette,
                        difference: received == null
                            ? null
                            : received - widget.totalAmount,
                        errorMessage: _errorMessage,
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: _NumberPad(
                              onDigit: _appendDigit,
                              onBackspace: _backspace,
                            ),
                          ),
                          SizedBox(width: _padGap.w),
                          Expanded(
                            child: _QuickAmounts(
                              palette: palette,
                              onQuickAmount: _addQuickAmount,
                              onFullAmount: _setFullAmount,
                            ),
                          ),
                        ],
                      ),
                    ] else
                      _NonCashSummary(
                        method: _method,
                        totalAmount: widget.totalAmount,
                      ),
                    SizedBox(height: AppSpacing.md.h),
                    _FooterBar(
                      label: _method == PaymentMethod.promptPay
                          ? 'แสดง QR รับเงิน'
                          : 'ตกลง',
                      icon: _method == PaymentMethod.promptPay
                          ? Icons.qr_code_2_rounded
                          : Icons.check_circle_rounded,
                      palette: palette,
                      canSubmit: _canSubmit,
                      onSubmit: _submit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const double _padGap = 8;

IconData _methodIcon(PaymentMethod method) => switch (method) {
  PaymentMethod.cash => Icons.payments_rounded,
  PaymentMethod.transfer => Icons.account_balance_rounded,
  PaymentMethod.promptPay => Icons.qr_code_2_rounded,
  PaymentMethod.card => Icons.credit_card_rounded,
};

StampCardPalette _methodPalette(PaymentMethod method) =>
    Pastel.of(switch (method) {
      PaymentMethod.cash => 'orange',
      PaymentMethod.transfer => 'teal',
      PaymentMethod.promptPay => 'blue',
      PaymentMethod.card => 'purple',
    });

String _methodShortLabel(PaymentMethod method) => switch (method) {
  PaymentMethod.cash => 'เงินสด',
  PaymentMethod.transfer => 'โอน',
  PaymentMethod.promptPay => 'QR',
  PaymentMethod.card => 'บัตร',
};

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.method, required this.totalAmount});

  final PaymentMethod method;
  final double totalAmount;

  @override
  Widget build(BuildContext context) {
    final palette = _methodPalette(method);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: Pastel.surface(palette)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 14.h),
        child: Row(
          children: [
            PastelIconTile(
              palette: palette,
              icon: _methodIcon(method),
              size: 40,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ชำระเงิน',
                    style: AppTypography.bodyS.copyWith(color: palette.muted),
                  ),
                  Text(
                    method.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headingH3.copyWith(
                      fontSize: 17.sp,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.sm.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'ยอดที่ต้องชำระ',
                  style: AppTypography.bodyS.copyWith(color: palette.muted),
                ),
                Text(
                  '${totalAmount.toStringAsFixed(2)} ฿',
                  style: AppTypography.headingH3.copyWith(
                    fontSize: 20.sp,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: palette.accentDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodSelector extends StatelessWidget {
  const _PaymentMethodSelector({
    required this.selected,
    required this.onChanged,
  });

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < PaymentMethod.values.length; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.sm.w),
          Expanded(
            child: _MethodChip(
              method: PaymentMethod.values[i],
              selected: PaymentMethod.values[i] == selected,
              onTap: () => onChanged(PaymentMethod.values[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _MethodChip extends StatelessWidget {
  const _MethodChip({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = _methodPalette(method);
    final radius = BorderRadius.circular(14.r);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? null : palette.slotBg,
            gradient: selected ? Pastel.surface(palette) : null,
            borderRadius: radius,
          ),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              foregroundDecoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: selected ? palette.accent : palette.slotBorder,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected)
                    PastelIconTile(
                      palette: palette,
                      icon: _methodIcon(method),
                      size: 28,
                    )
                  else
                    SizedBox(
                      height: 28.w,
                      child: Icon(
                        _methodIcon(method),
                        size: 20.sp,
                        color: palette.accent,
                      ),
                    ),
                  SizedBox(height: 4.h),
                  Text(
                    _methodShortLabel(method),
                    style: AppTypography.actionM.copyWith(
                      height: 1.4,
                      color: selected ? palette.ink : palette.muted,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

class _NonCashSummary extends StatelessWidget {
  const _NonCashSummary({required this.method, required this.totalAmount});

  final PaymentMethod method;
  final double totalAmount;

  @override
  Widget build(BuildContext context) {
    final palette = _methodPalette(method);
    return PastelCard(
      palette: palette,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg.w,
        vertical: 28.h,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            PastelIconTile(
              palette: palette,
              icon: _methodIcon(method),
              size: 56,
            ),
            SizedBox(height: 14.h),
            Text(
              'ยอดชำระ ${totalAmount.toStringAsFixed(2)} ฿',
              textAlign: TextAlign.center,
              style: AppTypography.headingH3.copyWith(
                color: palette.ink,
                fontSize: 22.sp,
                height: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(
              method == PaymentMethod.promptPay
                  ? 'กดปุ่มด้านล่างเพื่อแสดง QR รับเงิน'
                  : 'ยืนยันรับชำระด้วย${method.label}เต็มจำนวน',
              style: AppTypography.bodyS.copyWith(
                color: palette.muted,
                fontSize: 13.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({
    required this.value,
    required this.palette,
    this.difference,
    this.errorMessage,
  });

  final String value;
  final StampCardPalette palette;

  /// Cash received minus the total; `null` before any input.
  final double? difference;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final diff = difference;
    final change = Pastel.of('green');
    return PastelCard(
      palette: palette,
      radius: 18,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'รับเงินมา',
                      style: AppTypography.actionM.copyWith(
                        height: 1.4,
                        color: palette.muted,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    if (diff == null)
                      Text(
                        'ใส่จำนวนเงินที่รับ',
                        style: AppTypography.bodyS.copyWith(
                          color: palette.muted,
                          height: 1.6,
                        ),
                      )
                    else if (diff >= 0)
                      PastelChip(
                        label: 'เงินทอน ${diff.toStringAsFixed(2)} ฿',
                        background: change.slotBg,
                        foreground: change.accentDark,
                        border: change.slotBorder,
                        fontSize: 12,
                      )
                    else
                      PastelChip(
                        label: 'ขาดอีก ${(-diff).toStringAsFixed(2)} ฿',
                        background: PastelColors.dangerBg,
                        foreground: PastelColors.dangerInk,
                        border: PastelColors.dangerBorder,
                        fontSize: 12,
                      ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 220.w),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: AppTypography.displayTitle.copyWith(
                      fontSize: 36.sp,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: diff == null ? palette.muted : palette.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (errorMessage != null) ...[
            SizedBox(height: AppSpacing.xs.h),
            Text(
              errorMessage!,
              style: AppTypography.bodyS.copyWith(
                color: PastelColors.dangerInk,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NumberPad extends StatelessWidget {
  const _NumberPad({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    const keys = [
      ['7', '8', '9'],
      ['4', '5', '6'],
      ['1', '2', '3'],
      ['.', '0', 'back'],
    ];

    return Column(
      spacing: _padGap.w,
      children: [
        for (final row in keys)
          Row(
            spacing: _padGap.w,
            children: [
              for (final key in row)
                Expanded(
                  child: key == 'back'
                      ? _PadButton(
                          icon: Icons.backspace_rounded,
                          palette: Pastel.of('pink'),
                          onTap: onBackspace,
                        )
                      : _PadButton(label: key, onTap: () => onDigit(key)),
                ),
            ],
          ),
      ],
    );
  }
}

class _QuickAmounts extends StatelessWidget {
  const _QuickAmounts({
    required this.palette,
    required this.onQuickAmount,
    required this.onFullAmount,
  });

  final StampCardPalette palette;
  final ValueChanged<double> onQuickAmount;
  final VoidCallback onFullAmount;

  @override
  Widget build(BuildContext context) {
    const quick = <(String, double)>[
      ('1,000', 1000),
      ('500', 500),
      ('100', 100),
    ];
    return Column(
      spacing: _padGap.w,
      children: [
        for (final entry in quick)
          _PadButton(
            label: entry.$1,
            palette: palette,
            onTap: () => onQuickAmount(entry.$2),
          ),
        _PadButton(
          label: 'เต็ม',
          palette: Pastel.of('green'),
          onTap: onFullAmount,
        ),
      ],
    );
  }
}

class _PadButton extends StatelessWidget {
  const _PadButton({this.label, this.icon, this.palette, required this.onTap})
    : assert(label != null || icon != null);

  final String? label;
  final IconData? icon;

  /// Tints the key; `null` is a neutral digit key.
  final StampCardPalette? palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hue = palette;
    return SizedBox(
      height: 52.h,
      child: Material(
        color: hue?.bgMid ?? PastelColors.page,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
          side: BorderSide(color: hue?.slotBorder ?? PastelColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: icon != null
                ? Icon(
                    icon,
                    size: 22.sp,
                    color: hue?.accentDark ?? PastelColors.muted,
                  )
                : Text(
                    label!,
                    style: AppTypography.headingH4.copyWith(
                      fontSize: hue == null ? 20.sp : 16.sp,
                      height: 1.4,
                      color: hue?.accentDark ?? PastelColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _FooterBar extends StatelessWidget {
  const _FooterBar({
    required this.label,
    required this.icon,
    required this.palette,
    required this.canSubmit,
    required this.onSubmit,
  });

  final String label;
  final IconData icon;
  final StampCardPalette palette;
  final bool canSubmit;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: canSubmit
            ? Pastel.shadow(palette, alpha: 0.3, blur: 12, dy: 5)
            : null,
      ),
      child: FilledButton.icon(
        onPressed: canSubmit ? onSubmit : null,
        style: FilledButton.styleFrom(
          backgroundColor: Pastel.fill(palette),
          foregroundColor: Colors.white,
          disabledBackgroundColor: PastelColors.disabledBg,
          disabledForegroundColor: PastelColors.disabledInk,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
        icon: Icon(icon, size: 20.sp),
        label: Text(
          label,
          style: AppTypography.actionM.copyWith(
            color: canSubmit ? Colors.white : PastelColors.disabledInk,
            fontSize: 16.sp,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}
