import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/cart_item_entity.dart';

class CartQuantityDialog extends StatefulWidget {
  const CartQuantityDialog({super.key, required this.item});

  final CartItemEntity item;

  static Future<int?> show({
    required BuildContext context,
    required CartItemEntity item,
  }) {
    return showDialog<int>(
      context: context,
      builder: (context) => CartQuantityDialog(item: item),
    );
  }

  @override
  State<CartQuantityDialog> createState() => _CartQuantityDialogState();
}

class _CartQuantityDialogState extends State<CartQuantityDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.item.quantity}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 0) {
      setState(() => _errorMessage = 'กรุณาระบุจำนวนที่ถูกต้อง');
      return;
    }

    Navigator.of(context).pop(parsed);
  }

  int? get _quantity => int.tryParse(_controller.text.trim());

  void _step(int delta) {
    final next = (_quantity ?? 0) + delta;
    if (next < 0) return;
    setState(() {
      _errorMessage = null;
      _controller.value = TextEditingValue(
        text: '$next',
        selection: TextSelection.collapsed(offset: '$next'.length),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final palette = Pastel.of('blue');
    final stock = Pastel.of(item.availableStock <= 0 ? 'orange' : 'green');
    final quantityStyle = AppTypography.headingH4.copyWith(
      fontSize: 30.sp,
      height: 1.3,
      color: palette.ink,
    );

    return PastelDialog(
      palette: palette,
      icon: Icons.edit_rounded,
      title: 'แก้ไขจำนวน',
      subtitle: item.productName,
      maxWidth: 400,
      showClose: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: PastelChip(
              label: item.availableStock <= 0
                  ? 'คงเหลือ ${item.availableStock} ${item.unit} (ขายเกินได้)'
                  : 'คงเหลือ ${item.availableStock} ${item.unit}',
              background: stock.bgMid,
              foreground: stock.accentDark,
              border: stock.slotBorder,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            spacing: 12.w,
            children: [
              PastelIconButton(
                icon: Icons.remove_rounded,
                palette: palette,
                size: 52,
                tooltip: 'ลดจำนวน',
                onPressed: (_quantity ?? 0) > 0 ? () => _step(-1) : null,
              ),
              Expanded(
                child: Semantics(
                  label: 'จำนวน',
                  child: TextField(
                    controller: _controller,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() => _errorMessage = null),
                    onSubmitted: (_) => _submit(),
                    style: quantityStyle,
                    decoration: pastelInputDecoration(palette, hintText: '0')
                        .copyWith(
                          hintStyle: quantityStyle.copyWith(
                            color: palette.slotBorder,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 12.h,
                          ),
                        ),
                  ),
                ),
              ),
              PastelIconButton(
                icon: Icons.add_rounded,
                palette: palette,
                size: 52,
                tooltip: 'เพิ่มจำนวน',
                onPressed: () => _step(1),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            'จำนวน (${item.unit})',
            textAlign: TextAlign.center,
            style: AppTypography.bodyS.copyWith(color: PastelColors.muted),
          ),
          if (_errorMessage != null) ...[
            SizedBox(height: 12.h),
            PastelErrorBanner(message: _errorMessage!),
          ],
          SizedBox(height: 18.h),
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
                child: PastelButton(
                  label: 'ยืนยัน',
                  icon: Icons.check_circle_rounded,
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
