import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class ProductStatusIcon extends StatelessWidget {
  const ProductStatusIcon({
    super.key,
    required this.active,
    required this.label,
    required this.icon,
    this.inactiveLabel,
  });

  final bool active;
  final String label;
  final String? inactiveLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tip = active ? label : (inactiveLabel ?? 'ไม่$label');
    final borderColor =
        active ? const Color(0xFFFFD4B0) : AppColors.outline;
    final backgroundColor =
        active ? const Color(0xFFFFF5EE) : AppColors.neutralLightLight;
    final iconColor =
        active ? const Color(0xFFFF9025) : AppColors.neutralLightDarkest;

    return Tooltip(
      message: tip,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: borderColor),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 15, color: iconColor),
      ),
    );
  }
}

class ProductStatusIconRow extends StatelessWidget {
  const ProductStatusIconRow({
    super.key,
    required this.isActive,
    required this.isQuickKey,
    required this.isVatable,
    required this.earnsPoints,
    required this.tracksExpiry,
  });

  final bool isActive;
  final bool isQuickKey;
  final bool isVatable;
  final bool earnsPoints;
  final bool tracksExpiry;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ProductStatusIcon(
          active: isActive,
          label: 'เปิดขาย',
          inactiveLabel: 'ปิดขาย',
          icon: Icons.point_of_sale,
        ),
        const SizedBox(width: 4),
        ProductStatusIcon(
          active: isQuickKey,
          label: 'ปุ่มลัดหน้าขาย',
          inactiveLabel: 'ไม่ใช่ปุ่มลัด',
          icon: Icons.star,
        ),
        const SizedBox(width: 4),
        ProductStatusIcon(
          active: isVatable,
          label: 'มี VAT',
          inactiveLabel: 'ไม่มี VAT',
          icon: Icons.receipt_long_outlined,
        ),
        const SizedBox(width: 4),
        ProductStatusIcon(
          active: earnsPoints,
          label: 'ร่วมสะสมแต้ม',
          inactiveLabel: 'ไม่ร่วมสะสมแต้ม',
          icon: Icons.loyalty_outlined,
        ),
        const SizedBox(width: 4),
        ProductStatusIcon(
          active: tracksExpiry,
          label: 'ติดตามวันหมดอายุ',
          inactiveLabel: 'ไม่ติดตามวันหมดอายุ',
          icon: Icons.calendar_month_outlined,
        ),
      ],
    );
  }
}
