import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/cart_customer_entity.dart';
import '../../domain/loyalty/loyalty_points.dart';

class RedeemPointsDialog extends StatefulWidget {
  const RedeemPointsDialog({
    required this.customer,
    required this.subtotalBaht,
    required this.rules,
    super.key,
  });

  final CartCustomerEntity customer;
  final double subtotalBaht;
  final LoyaltyRules rules;

  /// Returns points to redeem (0 if skip).
  static Future<int?> show({
    required BuildContext context,
    required CartCustomerEntity customer,
    required double subtotalBaht,
    required LoyaltyRules rules,
  }) {
    if (!rules.redeemEnabled || customer.pointsBalance <= 0) {
      return Future.value(0);
    }
    return showDialog<int>(
      context: context,
      builder: (_) => RedeemPointsDialog(
        customer: customer,
        subtotalBaht: subtotalBaht,
        rules: rules,
      ),
    );
  }

  @override
  State<RedeemPointsDialog> createState() => _RedeemPointsDialogState();
}

class _RedeemPointsDialogState extends State<RedeemPointsDialog> {
  late final TextEditingController _controller;
  late RedeemResult _preview;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '0');
    _preview = calculateRedeemDiscount(
      pointsRedeemed: 0,
      pointsBalance: widget.customer.pointsBalance,
      subtotalBaht: widget.subtotalBaht,
      rules: widget.rules,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _recalc(String raw) {
    final points = int.tryParse(raw) ?? 0;
    setState(() {
      _preview = calculateRedeemDiscount(
        pointsRedeemed: points,
        pointsBalance: widget.customer.pointsBalance,
        subtotalBaht: widget.subtotalBaht,
        rules: widget.rules,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final payable = widget.subtotalBaht - _preview.discountBaht;
    return AlertDialog(
      title: Text('ใช้แต้ม', style: AppTypography.headingH4),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.customer.name} · คงเหลือ ${widget.customer.pointsBalance} แต้ม',
            style: AppTypography.bodyM,
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            '1 แต้ม = ฿${widget.rules.redeemBahtPerPoint}',
            style: AppTypography.bodyS,
          ),
          SizedBox(height: AppSpacing.sm.h),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'จำนวนแต้มที่ใช้',
            ),
            onChanged: _recalc,
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            'ส่วนลด ฿${_preview.discountBaht.toStringAsFixed(0)} · '
            'ยอดสุทธิ ฿${payable.toStringAsFixed(0)}',
            style: AppTypography.bodyM,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(0),
          child: const Text('ไม่ใช้แต้ม'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_preview.points),
          child: const Text('ยืนยัน'),
        ),
      ],
    );
  }
}
