import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/loyalty/loyalty_points.dart';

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
    final palette = Pastel.of('orange');
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: PastelDialog(
        palette: palette,
        icon: Icons.stars_rounded,
        title: 'ใช้แต้มสะสม',
        subtitle:
            '${widget.customer.name} · 1 แต้ม = ${widget.rules.redeemBahtPerPoint} ฿',
        maxWidth: 560,
        showClose: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
              spacing: 12.w,
              children: [
                Expanded(
                  child: PastelButton(
                    label: editing ? 'ไม่ใช้แต้ม' : 'ยกเลิก',
                    palette: palette,
                    variant: editing
                        ? PastelButtonVariant.danger
                        : PastelButtonVariant.secondary,
                    onPressed: () =>
                        Navigator.of(context).pop(editing ? 0 : null),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: PastelButton(
                    label: _points > 0
                        ? 'ใช้ $_points แต้ม ลด ${_money(preview.discountBaht)} ฿'
                        : 'ใช้แต้ม',
                    icon: Icons.check_circle_rounded,
                    palette: palette,
                    onPressed: _points > 0 ? _confirm : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeft(RedeemResult preview) {
    final balance = widget.customer.pointsBalance;
    final limitedByBill = _max < balance;
    final palette = Pastel.of('orange');
    final saving = Pastel.of('green');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PastelCard(
          palette: palette,
          radius: 18,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          child: Column(
            children: [
              Text(
                'จำนวนแต้มที่ใช้',
                style: AppTypography.actionM.copyWith(
                  height: 1.4,
                  color: palette.muted,
                ),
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
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: _points > 0
                              ? palette.accentDark
                              : palette.muted,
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
                  color: _capped ? PastelColors.dangerInk : palette.muted,
                  fontWeight: _capped ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          spacing: 6.w,
          children: [
            for (final value in _quickPicks)
              Expanded(
                child: _QuickChip(
                  label: '$value',
                  palette: palette,
                  selected: _points == value,
                  onTap: () => _pick(value),
                ),
              ),
            Expanded(
              flex: 2,
              child: _QuickChip(
                label: 'ใช้สูงสุด ($_max)',
                palette: saving,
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
            color: PastelColors.page,
            border: Border.all(color: PastelColors.border),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Column(
            children: [
              _Line('ยอดก่อนใช้แต้ม', '${_money(widget.subtotalBaht)} ฿'),
              _Line(
                'ส่วนลดแต้ม',
                '-${_money(preview.discountBaht)} ฿',
                color: preview.points > 0 ? saving.accentDark : null,
              ),
              _Line('แต้มคงเหลือหลังใช้', '${balance - preview.points} แต้ม'),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: const Divider(height: 1, color: PastelColors.border),
              ),
              Row(
                children: [
                  Text(
                    'ยอดชำระ',
                    style: AppTypography.bodyM.copyWith(
                      fontWeight: FontWeight.w600,
                      color: PastelColors.ink,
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
                          color: palette.accentDark,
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
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyS.copyWith(color: PastelColors.muted),
            ),
          ),
          Text(
            value,
            style: AppTypography.bodyS.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: color ?? PastelColors.ink,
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
    final palette = Pastel.of('orange');
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: palette.accentDark,
        disabledBackgroundColor: Colors.white.withValues(alpha: 0.5),
        disabledForegroundColor: palette.slotBorder,
        fixedSize: Size.square(44.r),
      ),
      icon: Icon(icon, size: 22.r),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final StampCardPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Pastel.fill(palette) : palette.slotBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        side: BorderSide(
          color: selected ? Pastel.fill(palette) : palette.slotBorder,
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
                color: selected ? Colors.white : palette.accentDark,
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

  Widget _key(
    Widget child,
    VoidCallback onTap, {
    String? label,
    StampCardPalette? palette,
  }) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: palette?.bgMid ?? PastelColors.page,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
            side: BorderSide(color: palette?.slotBorder ?? PastelColors.border),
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
        color: PastelColors.ink,
      ),
    ),
    () => onDigit(value),
  );

  Widget _row(List<Widget> keys) => Row(spacing: 8.w, children: keys);

  @override
  Widget build(BuildContext context) {
    final clear = Pastel.of('purple');
    final back = Pastel.of('pink');
    return Column(
      spacing: 8.h,
      children: [
        _row([_digit(1), _digit(2), _digit(3)]),
        _row([_digit(4), _digit(5), _digit(6)]),
        _row([_digit(7), _digit(8), _digit(9)]),
        _row([
          _key(
            Text(
              'ล้าง',
              style: AppTypography.bodyM.copyWith(
                fontWeight: FontWeight.w600,
                color: clear.accentDark,
              ),
            ),
            onClear,
            palette: clear,
          ),
          _digit(0),
          _key(
            Icon(Icons.backspace_rounded, size: 22.r, color: back.accentDark),
            onBackspace,
            label: 'ลบตัวเลข',
            palette: back,
          ),
        ]),
      ],
    );
  }
}
