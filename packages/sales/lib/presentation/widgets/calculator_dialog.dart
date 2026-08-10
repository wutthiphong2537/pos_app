import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class CalculatorDialog extends StatefulWidget {
  const CalculatorDialog({super.key});

  static Future<void> show({required BuildContext context}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const CalculatorDialog(),
    );
  }

  @override
  State<CalculatorDialog> createState() => _CalculatorDialogState();
}

class _CalculatorDialogState extends State<CalculatorDialog> {
  String _display = '0';
  double? _accumulator;
  String? _pendingOperator;
  bool _resetOnNextDigit = false;

  String get _formattedDisplay {
    final value = double.tryParse(_display);
    if (value == null) {
      return _display;
    }
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  void _appendDigit(String digit) {
    setState(() {
      if (_resetOnNextDigit || _display == '0') {
        _display = digit == '.' ? '0.' : digit;
        _resetOnNextDigit = false;
        return;
      }
      if (digit == '.' && _display.contains('.')) {
        return;
      }
      _display += digit;
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _accumulator = null;
      _pendingOperator = null;
      _resetOnNextDigit = false;
    });
  }

  void _backspace() {
    setState(() {
      if (_resetOnNextDigit || _display.length <= 1) {
        _display = '0';
        _resetOnNextDigit = false;
        return;
      }
      _display = _display.substring(0, _display.length - 1);
      if (_display.isEmpty || _display == '-') {
        _display = '0';
      }
    });
  }

  void _setOperator(String operator) {
    setState(() {
      final current = double.tryParse(_display) ?? 0;
      if (_accumulator != null && _pendingOperator != null && !_resetOnNextDigit) {
        _accumulator = _apply(_accumulator!, current, _pendingOperator!);
        _display = _formatValue(_accumulator!);
      } else {
        _accumulator = current;
      }
      _pendingOperator = operator;
      _resetOnNextDigit = true;
    });
  }

  void _equals() {
    setState(() {
      if (_accumulator == null || _pendingOperator == null) {
        return;
      }
      final current = double.tryParse(_display) ?? 0;
      _accumulator = _apply(_accumulator!, current, _pendingOperator!);
      _display = _formatValue(_accumulator!);
      _accumulator = null;
      _pendingOperator = null;
      _resetOnNextDigit = true;
    });
  }

  double _apply(double a, double b, String operator) {
    switch (operator) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? 0 : a / b;
      default:
        return b;
    }
  }

  String _formatValue(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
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
        constraints: BoxConstraints(maxWidth: 320.w),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CalculatorDisplay(
                value: _formattedDisplay,
                expression: _pendingOperator != null && _accumulator != null
                    ? '${_formatValue(_accumulator!)} $_pendingOperator'
                    : null,
              ),
              _CalculatorKeypad(
                onDigit: _appendDigit,
                onOperator: _setOperator,
                onEquals: _equals,
                onClear: _clear,
                onBackspace: _backspace,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalculatorDisplay extends StatelessWidget {
  const _CalculatorDisplay({
    required this.value,
    this.expression,
  });

  final String value;
  final String? expression;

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
            SizedBox(
              height: 20.h,
              child: Text(
                expression ?? '',
                style: AppTypography.captionM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              value,
              style: AppTypography.displayTitle.copyWith(
                fontSize: 40.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalculatorKeypad extends StatelessWidget {
  const _CalculatorKeypad({
    required this.onDigit,
    required this.onOperator,
    required this.onEquals,
    required this.onClear,
    required this.onBackspace,
  });

  final ValueChanged<String> onDigit;
  final ValueChanged<String> onOperator;
  final VoidCallback onEquals;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  static const _borderColor = AppColors.outline;

  @override
  Widget build(BuildContext context) {
    return Table(
      border: TableBorder.all(color: _borderColor, width: 0.5),
      defaultColumnWidth: const FlexColumnWidth(),
      children: [
        _row([
          _CalcCell(label: 'C', accent: true, onTap: onClear),
          _CalcCell(icon: Icons.backspace_outlined, onTap: onBackspace),
          _CalcCell(label: '÷', accent: true, onTap: () => onOperator('÷')),
          _CalcCell(label: '×', accent: true, onTap: () => onOperator('×')),
        ]),
        _row([
          _CalcCell(label: '7', onTap: () => onDigit('7')),
          _CalcCell(label: '8', onTap: () => onDigit('8')),
          _CalcCell(label: '9', onTap: () => onDigit('9')),
          _CalcCell(label: '-', accent: true, onTap: () => onOperator('-')),
        ]),
        _row([
          _CalcCell(label: '4', onTap: () => onDigit('4')),
          _CalcCell(label: '5', onTap: () => onDigit('5')),
          _CalcCell(label: '6', onTap: () => onDigit('6')),
          _CalcCell(label: '+', accent: true, onTap: () => onOperator('+')),
        ]),
        _row([
          _CalcCell(label: '1', onTap: () => onDigit('1')),
          _CalcCell(label: '2', onTap: () => onDigit('2')),
          _CalcCell(label: '3', onTap: () => onDigit('3')),
          _EqualsCell(onTap: onEquals),
        ]),
        _row([
          _CalcCell(label: '0', onTap: () => onDigit('0')),
          _CalcCell(label: '.', onTap: () => onDigit('.')),
          const SizedBox.shrink(),
          const SizedBox.shrink(),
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

class _CalcCell extends StatelessWidget {
  const _CalcCell({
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
                    fontSize: accent ? 20.sp : 18.sp,
                    color: accent ? AppColors.primary : AppColors.onSurface,
                    fontWeight: accent ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
        ),
      ),
    );
  }
}

class _EqualsCell extends StatelessWidget {
  const _EqualsCell({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Text(
            '=',
            style: AppTypography.actionM.copyWith(
              color: AppColors.onPrimary,
              fontSize: 22.sp,
            ),
          ),
        ),
      ),
    );
  }
}
