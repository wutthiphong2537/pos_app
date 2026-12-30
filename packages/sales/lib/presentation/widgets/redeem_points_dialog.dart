import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/loyalty/loyalty_points.dart';

const _accentInk = Color(0xFFB45309);
const _savingInk = Color(0xFF1A7340);

String _money(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(2);

class RedeemPointsDialog extends StatefulWidget {
  const RedeemPointsDialog({
    required this.customer,
    required this.subtotalBaht,
    required this.rules,
    this.initialPoints = 0,
    super.key,
  });

  final CartCustomerEntity customer;
  final double subtotalBaht;
  final LoyaltyRules rules;
  final int initialPoints;

  /// Returns points to redeem (0 to stop using points, null when dismissed).
  static Future<int?> show({
    required BuildContext context,
    required CartCustomerEntity customer,
    required double subtotalBaht,
    required LoyaltyRules rules,
    int initialPoints = 0,
  }) {
    return showDialog<int>(
      context: context,
      builder: (_) => RedeemPointsDialog(
        customer: customer,
        subtotalBaht: subtotalBaht,
        rules: rules,
        initialPoints: initialPoints,
      ),
    );
  }

  @override
  State<RedeemPointsDialog> createState() => _RedeemPointsDialogState();
}

class _RedeemPointsDialogState extends State<RedeemPointsDialog> {
  late final int _max = maxRedeemablePoints(
    pointsBalance: widget.customer.pointsBalance,
    subtotalBaht: widget.subtotalBaht,
    rules: widget.rules,
  );
  late int _points = widget.initialPoints.clamp(0, _max);

  /// The next digit replaces a value picked by a chip or loaded on open.
  var _replaceOnType = true;
  var _capped = false;

  RedeemResult get _preview => calculateRedeemDiscount(
    pointsRedeemed: _points,
    pointsBalance: widget.customer.pointsBalance,
    subtotalBaht: widget.subtotalBaht,
    rules: widget.rules,
  );

  List<int> get _quickPicks {
    final picks = [10, 20, 50, 100, 200, 500].where((v) => v < _max).toList();
    return picks.length > 3 ? picks.sublist(picks.length - 3) : picks;
  }

  void _pick(int value) => setState(() {
    _points = value.clamp(0, _max);
    _replaceOnType = true;
    _capped = false;
  });

  void _type(int digit) {
    final next = (_replaceOnType ? 0 : _points) * 10 + digit;
    setState(() {
      _capped = next > _max;
      _points = next.clamp(0, _max);
      _replaceOnType = false;
    });
  }

  void _backspace() => setState(() {
    _points ~/= 10;
    _replaceOnType = false;
    _capped = false;
  });

  void _confirm() {
    if (_points > 0 || widget.initialPoints > 0) {
      Navigator.of(context).pop(_points);
    }
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      _backspace();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _confirm();
      return KeyEventResult.handled;
    }
    final digit = int.tryParse(event.character ?? '');
    if (digit != null && digit >= 0 && digit <= 9) {
      _type(digit);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final editing = widget.initialPoints > 0;
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl.w,
        vertical: AppSpacing.md.h,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
      ),
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 560.w),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context),
                SizedBox(height: 16.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildLeft(preview)),
                    SizedBox(width: 16.w),
                    SizedBox(
                      width: 210.w,
                      child: _Keypad(
                        onDigit: _type,
                        onBackspace: _backspace,
                        onClear: () => _pick(0),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18.h),
                Row(
                  children: [
                    Expanded(
                      child: CommonButton(
                        label: editing ? 'ไม่ใช้แต้ม' : 'ยกเลิก',
                        variant: CommonButtonVariant.secondary,
                        onPressed: () =>
                            Navigator.of(context).pop(editing ? 0 : null),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      flex: 2,
                      child: CommonButton(
                        label: _points > 0
                            ? 'ใช้ $_points แต้ม ลด ${_money(preview.discountBaht)} ฿'
                            : 'ใช้แต้ม',
                        onPressed: _points > 0 ? _confirm : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40.r,
          height: 40.r,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.md.r),
          ),
          child: Icon(
            Icons.stars_rounded,
            size: 24.r,
            color: AppColors.onPrimary,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ใช้แต้มสะสม',
                style: AppTypography.headingH3.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
              Text(
                '${widget.customer.name} · 1 แต้ม = ${widget.rules.redeemBahtPerPoint} ฿',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyS,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'ปิด',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.close_rounded,
            size: 22.r,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildLeft(RedeemResult preview) {
    final balance = widget.customer.pointsBalance;
    final limitedByBill = _max < balance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFE9D2), AppColors.highlightLightest],
            ),
            border: Border.all(color: AppColors.highlightLight),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Column(
            children: [
              Text(
                'จำนวนแต้มที่ใช้',
                style: AppTypography.bodyS.copyWith(color: _accentInk),
              ),
              Row(
                children: [
                  _StepButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'ลด 1 แต้ม',
                    onTap: _points > 0 ? () => _pick(_points - 1) : null,
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$_points',
                        style: AppTypography.displayTitle.copyWith(
                          fontSize: 36.sp,
                          fontWeight: FontWeight.w700,
                          color: _points > 0
                              ? _accentInk
                              : AppColors.neutralLightDarkest,
                        ),
                      ),
                    ),
                  ),
                  _StepButton(
                    icon: Icons.add_rounded,
                    tooltip: 'เพิ่ม 1 แต้ม',
                    onTap: _points < _max ? () => _pick(_points + 1) : null,
                  ),
                ],
              ),
              Text(
                _capped
                    ? 'ใช้ได้สูงสุด $_max แต้ม'
                    : limitedByBill
                    ? 'มี $balance แต้ม · บิลนี้ใช้ได้ $_max แต้ม'
                    : 'มีแต้มทั้งหมด $balance แต้ม',
                textAlign: TextAlign.center,
                style: AppTypography.bodyS.copyWith(
                  color: _capped ? AppColors.warningDark : null,
                  fontWeight: _capped ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            for (final value in _quickPicks) ...[
              Expanded(
                child: _QuickChip(
                  label: '$value',
                  selected: _points == value,
                  onTap: () => _pick(value),
                ),
              ),
              SizedBox(width: 6.w),
            ],
            Expanded(
              flex: 2,
              child: _QuickChip(
                label: 'ใช้สูงสุด ($_max)',
                selected: _points == _max,
                onTap: () => _pick(_max),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border.all(color: AppColors.outline),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Column(
            children: [
              _Line('ยอดก่อนใช้แต้ม', '${_money(widget.subtotalBaht)} ฿'),
              _Line(
                'ส่วนลดแต้ม',
                '-${_money(preview.discountBaht)} ฿',
                color: preview.points > 0 ? _savingInk : null,
              ),
              _Line('แต้มคงเหลือหลังใช้', '${balance - preview.points} แต้ม'),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: const Divider(height: 1, color: AppColors.outline),
              ),
              Row(
                children: [
                  Text(
                    'ยอดชำระ',
                    style: AppTypography.bodyM.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${_money(widget.subtotalBaht - preview.discountBaht)} ฿',
                        style: AppTypography.bodyM.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.bodyS)),
          Text(
            value,
            style: AppTypography.bodyS.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: color ?? AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: _accentInk,
        disabledBackgroundColor: AppColors.surface.withValues(alpha: 0.5),
        disabledForegroundColor: AppColors.neutralLightDark,
        fixedSize: Size.square(44.r),
      ),
      icon: Icon(icon, size: 22.r),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.highlightLightest : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.neutralLightDark,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        canRequestFocus: false,
        child: Container(
          height: 40.h,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTypography.bodyM.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: selected ? _accentInk : AppColors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;

  Widget _key(Widget child, VoidCallback onTap, {String? label}) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            side: const BorderSide(color: AppColors.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            canRequestFocus: false,
            child: SizedBox(
              height: 68.h,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }

  Widget _digit(int value) => _key(
    Text(
      '$value',
      style: AppTypography.bodyM.copyWith(
        fontSize: 22.sp,
        fontWeight: FontWeight.w600,
      ),
    ),
    () => onDigit(value),
  );

  Widget _row(List<Widget> keys) => Row(
    children: [
      for (var i = 0; i < keys.length; i++) ...[
        if (i > 0) SizedBox(width: 8.w),
        keys[i],
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final rows = [
      _row([_digit(1), _digit(2), _digit(3)]),
      _row([_digit(4), _digit(5), _digit(6)]),
      _row([_digit(7), _digit(8), _digit(9)]),
      _row([
        _key(
          Text(
            'ล้าง',
            style: AppTypography.bodyM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          onClear,
        ),
        _digit(0),
        _key(
          Icon(
            Icons.backspace_outlined,
            size: 20.r,
            color: AppColors.onSurfaceVariant,
          ),
          onBackspace,
          label: 'ลบตัวเลข',
        ),
      ]),
    ];
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) SizedBox(height: 8.h),
          rows[i],
        ],
      ],
    );
  }
}
