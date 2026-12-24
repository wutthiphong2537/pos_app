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
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.xl.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 440.w),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DialogHeader(method: _method, totalAmount: widget.totalAmount),
              _PaymentMethodSelector(
                selected: _method,
                onChanged: (method) => setState(() {
                  _method = method;
                  _errorMessage = null;
                }),
              ),
              if (_method == PaymentMethod.cash) ...[
                _AmountDisplay(
                  value: _displayText,
                  errorMessage: _errorMessage,
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md.w,
                    AppSpacing.sm.h,
                    AppSpacing.md.w,
                    AppSpacing.md.h,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _NumberPad(
                          onDigit: _appendDigit,
                          onBackspace: _backspace,
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm.w),
                      Expanded(
                        child: _QuickAmounts(
                          onQuickAmount: _addQuickAmount,
                          onFullAmount: _setFullAmount,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else
                _NonCashSummary(
                  method: _method,
                  totalAmount: widget.totalAmount,
                ),
              _FooterBar(
                label: _method == PaymentMethod.promptPay
                    ? 'แสดง QR รับเงิน'
                    : 'ตกลง',
                canSubmit: _canSubmit,
                onSubmit: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _methodIcon(PaymentMethod method) => switch (method) {
  PaymentMethod.cash => Icons.payments_outlined,
  PaymentMethod.transfer => Icons.account_balance_outlined,
  PaymentMethod.promptPay => Icons.qr_code_2_outlined,
  PaymentMethod.card => Icons.credit_card_outlined,
};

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
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg.w,
        vertical: AppSpacing.md.h,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.outline.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          Icon(_methodIcon(method), color: AppColors.primary, size: 22.w),
          SizedBox(width: AppSpacing.sm.w),
          Text(method.label, style: AppTypography.headingH3),
          const Spacer(),
          Text(
            'ยอด ${totalAmount.toStringAsFixed(2)} ฿',
            style: AppTypography.bodyM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.w,
        AppSpacing.md.h,
        AppSpacing.md.w,
        0,
      ),
      child: Row(
        children: [
          for (var i = 0; i < PaymentMethod.values.length; i++) ...[
            if (i > 0) SizedBox(width: AppSpacing.xs.w),
            Expanded(
              child: _MethodChip(
                method: PaymentMethod.values[i],
                selected: PaymentMethod.values[i] == selected,
                onTap: () => onChanged(PaymentMethod.values[i]),
              ),
            ),
          ],
        ],
      ),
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
    final radius = BorderRadius.circular(AppRadius.sm.r);
    return Material(
      color: selected ? AppColors.selectedSurface : AppColors.neutralLightLight,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? AppColors.brand : AppColors.outline,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _methodIcon(method),
                size: 18.sp,
                color: selected ? AppColors.brand : AppColors.onSurfaceVariant,
              ),
              SizedBox(height: 2.h),
              Text(
                _methodShortLabel(method),
                style: AppTypography.captionM.copyWith(
                  color: selected ? AppColors.brand : AppColors.onSurface,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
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
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg.w,
        vertical: AppSpacing.xl.h,
      ),
      child: Column(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: AppColors.selectedSurface,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
            child: Icon(
              _methodIcon(method),
              size: 28.sp,
              color: AppColors.brand,
            ),
          ),
          SizedBox(height: AppSpacing.md.h),
          Text(
            'ยอดชำระ ${totalAmount.toStringAsFixed(2)} ฿',
            style: AppTypography.headingH3.copyWith(
              color: AppColors.onSurface,
              fontSize: 22.sp,
            ),
          ),
          SizedBox(height: AppSpacing.xs.h),
          Text(
            method == PaymentMethod.promptPay
                ? 'กดปุ่มด้านล่างเพื่อแสดง QR รับเงิน'
                : 'ยืนยันรับชำระด้วย${method.label}เต็มจำนวน',
            style: AppTypography.bodyS.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({required this.value, this.errorMessage});

  final String value;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg.w,
        AppSpacing.lg.h,
        AppSpacing.lg.w,
        AppSpacing.sm.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            value,
            style: AppTypography.displayTitle.copyWith(
              fontSize: 40.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          if (errorMessage != null) ...[
            SizedBox(height: AppSpacing.xs.h),
            Text(
              errorMessage!,
              style: AppTypography.captionM.copyWith(color: AppColors.error),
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
      children: [
        for (final row in keys) ...[
          Row(
            children: [
              for (final key in row)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(3.w),
                    child: key == 'back'
                        ? _PadButton(
                            icon: Icons.backspace_outlined,
                            onTap: onBackspace,
                          )
                        : _PadButton(label: key, onTap: () => onDigit(key)),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _QuickAmounts extends StatelessWidget {
  const _QuickAmounts({
    required this.onQuickAmount,
    required this.onFullAmount,
  });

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
      children: [
        for (final entry in quick)
          Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: _PadButton(
              label: entry.$1,
              accent: true,
              onTap: () => onQuickAmount(entry.$2),
            ),
          ),
        _PadButton(label: 'เต็ม', accent: true, onTap: onFullAmount),
      ],
    );
  }
}

class _PadButton extends StatelessWidget {
  const _PadButton({
    this.label,
    this.icon,
    this.accent = false,
    required this.onTap,
  }) : assert(label != null || icon != null);

  final String? label;
  final IconData? icon;
  final bool accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52.h,
      child: Material(
        color: accent
            ? AppColors.primary.withValues(alpha: 0.08)
            : AppColors.neutralLightLight,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm.r),
          child: Center(
            child: icon != null
                ? Icon(icon, size: 22.sp, color: AppColors.onSurfaceVariant)
                : Text(
                    label!,
                    style: AppTypography.headingH4.copyWith(
                      fontSize: accent ? 15.sp : 18.sp,
                      color: accent ? AppColors.primary : AppColors.onSurface,
                      fontWeight: accent ? FontWeight.w600 : FontWeight.w500,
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
    required this.canSubmit,
    required this.onSubmit,
  });

  final String label;
  final bool canSubmit;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.outline.withValues(alpha: 0.5)),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48.h,
        child: FilledButton(
          onPressed: canSubmit ? onSubmit : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.highlightLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
          ),
          child: Text(
            label,
            style: AppTypography.actionM.copyWith(
              color: AppColors.onPrimary,
              fontSize: 16.sp,
            ),
          ),
        ),
      ),
    );
  }
}
