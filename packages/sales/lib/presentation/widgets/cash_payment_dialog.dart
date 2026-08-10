import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class CashPaymentDialog extends StatefulWidget {
  const CashPaymentDialog({
    super.key,
    required this.totalAmount,
  });

  final double totalAmount;

  static Future<double?> show({
    required BuildContext context,
    required double totalAmount,
  }) {
    return showDialog<double>(
      context: context,
      barrierDismissible: true,
      builder: (context) => CashPaymentDialog(totalAmount: totalAmount),
    );
  }

  @override
  State<CashPaymentDialog> createState() => _CashPaymentDialogState();
}

class _CashPaymentDialogState extends State<CashPaymentDialog> {
  String _input = '';
  String? _errorMessage;

  double? get _cashReceived {
    if (_input.isEmpty) {
      return null;
    }
    return double.tryParse(_input);
  }

  bool get _canSubmit {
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
    final received = _cashReceived;
    if (received == null) {
      setState(() => _errorMessage = 'กรุณาระบุจำนวนเงิน');
      return;
    }
    if (received < widget.totalAmount) {
      setState(() => _errorMessage = 'เงินที่รับน้อยกว่ายอดชำระ');
      return;
    }
    Navigator.of(context).pop(received);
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
        constraints: BoxConstraints(maxWidth: 360.w),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _AmountDisplay(
                value: _displayText,
                errorMessage: _errorMessage,
              ),
              _KeypadGrid(
                totalAmount: widget.totalAmount,
                canSubmit: _canSubmit,
                onDigit: _appendDigit,
                onBackspace: _backspace,
                onQuickAmount: _addQuickAmount,
                onFullAmount: _setFullAmount,
                onSubmit: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({
    required this.value,
    this.errorMessage,
  });

  final String value;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.neutralLightLight,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg.w,
          vertical: AppSpacing.lg.h,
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
      ),
    );
  }
}

class _KeypadGrid extends StatelessWidget {
  const _KeypadGrid({
    required this.totalAmount,
    required this.canSubmit,
    required this.onDigit,
    required this.onBackspace,
    required this.onQuickAmount,
    required this.onFullAmount,
    required this.onSubmit,
  });

  final double totalAmount;
  final bool canSubmit;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final ValueChanged<double> onQuickAmount;
  final VoidCallback onFullAmount;
  final VoidCallback onSubmit;

  static const _borderColor = AppColors.outline;

  @override
  Widget build(BuildContext context) {
    return Table(
      border: TableBorder.all(color: _borderColor, width: 0.5),
      defaultColumnWidth: const FlexColumnWidth(),
      children: [
        _row([
          _KeyCell(label: '7', onTap: () => onDigit('7')),
          _KeyCell(label: '8', onTap: () => onDigit('8')),
          _KeyCell(label: '9', onTap: () => onDigit('9')),
          _KeyCell(
            label: '1,000',
            accent: true,
            onTap: () => onQuickAmount(1000),
          ),
        ]),
        _row([
          _KeyCell(label: '4', onTap: () => onDigit('4')),
          _KeyCell(label: '5', onTap: () => onDigit('5')),
          _KeyCell(label: '6', onTap: () => onDigit('6')),
          _KeyCell(
            label: '500',
            accent: true,
            onTap: () => onQuickAmount(500),
          ),
        ]),
        _row([
          _KeyCell(label: '1', onTap: () => onDigit('1')),
          _KeyCell(label: '2', onTap: () => onDigit('2')),
          _KeyCell(label: '3', onTap: () => onDigit('3')),
          _KeyCell(
            label: '100',
            accent: true,
            onTap: () => onQuickAmount(100),
          ),
        ]),
        _row([
          _KeyCell(label: '.', onTap: () => onDigit('.')),
          _KeyCell(label: '0', onTap: () => onDigit('0')),
          _KeyCell(
            icon: Icons.backspace_outlined,
            onTap: onBackspace,
          ),
          _KeyCell(
            label: 'เต็ม',
            accent: true,
            onTap: onFullAmount,
          ),
        ]),
        _row([
          _KeyCell(
            icon: Icons.person_add_outlined,
            onTap: () {},
          ),
          _KeyCell(
            icon: Icons.edit_note_outlined,
            onTap: () {},
          ),
          _KeyCell(
            icon: Icons.currency_exchange_outlined,
            onTap: () {},
          ),
          _ConfirmCell(enabled: canSubmit, onTap: onSubmit),
        ]),
      ],
    );
  }

  TableRow _row(List<Widget> cells) {
    return TableRow(
      children: cells
          .map(
            (cell) => SizedBox(
              height: 56.h,
              child: cell,
            ),
          )
          .toList(),
    );
  }
}

class _KeyCell extends StatelessWidget {
  const _KeyCell({
    this.label,
    this.icon,
    this.accent = false,
    this.onTap,
  }) : assert(label != null || icon != null);

  final String? label;
  final IconData? icon;
  final bool accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: icon != null
              ? Icon(
                  icon,
                  size: 22.sp,
                  color: AppColors.onSurfaceVariant,
                )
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
    );
  }
}

class _ConfirmCell extends StatelessWidget {
  const _ConfirmCell({
    required this.enabled,
    required this.onTap,
  });

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? AppColors.primary : AppColors.highlightLight,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Center(
          child: Text(
            'ตกลง',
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
