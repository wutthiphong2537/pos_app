import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../domain/customer_group.dart';
import '../../domain/entities/member_dashboard_entity.dart';
import '../../domain/payment_method_label.dart';
import '../../domain/point_ledger_reason.dart';
import 'member_sale_dialog.dart';
import 'member_stamp_card.dart';

class MemberDashboardPanel extends StatelessWidget {
  const MemberDashboardPanel({
    required this.dashboard,
    this.onEdit,
    this.onToggleActive,
    super.key,
  });

  final MemberDashboardEntity dashboard;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleActive;

  @override
  Widget build(BuildContext context) {
    final member = dashboard.member;
    final purchases = dashboard.purchases;
    final points = dashboard.points;
    final initial = member.name.trim().isEmpty
        ? '?'
        : member.name.trim().characters.first;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg.w,
        AppSpacing.md.h,
        AppSpacing.lg.w,
        AppSpacing.lg.h,
      ),
      children: [
        CommonCard(
          padding: EdgeInsets.all(AppSpacing.md.w),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32.r,
                backgroundColor: AppColors.primary,
                child: Text(
                  initial,
                  style: AppTypography.displayTitle.copyWith(
                    color: AppColors.onPrimary,
                    fontSize: 22.sp,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: AppTypography.displayTitle),
                    SizedBox(height: AppSpacing.sm.h),
                    Wrap(
                      spacing: AppSpacing.xs.w,
                      runSpacing: AppSpacing.xs.h,
                      children: [
                        _Chip(label: member.code),
                        _Chip(label: customerGroupLabel(member.customerGroup)),
                        _Chip(
                          label: member.isActive ? 'ใช้งาน' : 'ปิดใช้',
                          tone: member.isActive
                              ? AppColors.successLight
                              : AppColors.errorLight,
                          foreground: member.isActive
                              ? AppColors.successDark
                              : AppColors.error,
                        ),
                        if (member.phone.isNotEmpty) _Chip(label: member.phone),
                      ],
                    ),
                  ],
                ),
              ),
              if (onEdit != null || onToggleActive != null) ...[
                SizedBox(width: AppSpacing.sm.w),
                if (onToggleActive != null)
                  CommonButton(
                    label: member.isActive ? 'ปิดใช้' : 'เปิดใช้',
                    variant: CommonButtonVariant.secondary,
                    expand: false,
                    onPressed: onToggleActive,
                  ),
                if (onEdit != null) ...[
                  SizedBox(width: AppSpacing.sm.w),
                  CommonButton(
                    label: 'แก้ไข',
                    expand: false,
                    onPressed: onEdit,
                  ),
                ],
              ],
            ],
          ),
        ),
        SizedBox(height: AppSpacing.md.h),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _KpiCard(
                  icon: Icons.stars_rounded,
                  iconColor: AppColors.warningMedium,
                  iconBg: AppColors.warningLight,
                  label: 'แต้มคงเหลือ',
                  value: '${member.pointsBalance}',
                  hint: dashboard.historyFromCloud
                      ? 'ได้ ${points.earned} · ใช้ ${points.redeemed}'
                      : 'ยอดแต้มจากข้อมูลในเครื่อง',
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: _KpiCard(
                  icon: Icons.payments_outlined,
                  iconColor: AppColors.primary,
                  iconBg: AppColors.highlightLightest,
                  label: 'ยอดซื้อสะสม',
                  value: '฿${purchases.spentAmount.toStringAsFixed(2)}',
                  hint: purchases.voidedCount > 0
                      ? 'ไม่รวมบิลยกเลิก ${purchases.voidedCount} ใบ'
                      : 'เฉพาะบิลที่ชำระแล้ว',
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: _KpiCard(
                  icon: Icons.receipt_long_outlined,
                  iconColor: AppColors.systemInfo,
                  iconBg: const Color(0xFFEFF8FF),
                  label: 'จำนวนบิล',
                  value: '${purchases.paidCount}',
                  hint: purchases.lastPaidAt == null
                      ? 'ยังไม่มีบิล'
                      : 'ล่าสุด ${purchases.lastPaidAt!.toThaiDateTimeRow()}',
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: _KpiCard(
                  icon: Icons.local_offer_outlined,
                  iconColor: AppColors.systemPurple,
                  iconBg: const Color(0xFFF4F3FF),
                  label: 'คูปอง / โปร',
                  value:
                      '${purchases.couponBillCount} / ${purchases.promoBillCount}',
                  hint: purchases.pointsRedeemedAmount > 0
                      ? 'ลดจากแต้ม ฿${purchases.pointsRedeemedAmount.toStringAsFixed(2)}'
                      : 'นับจากบิลของสมาชิกนี้',
                ),
              ),
            ],
          ),
        ),
        if (!dashboard.historyFromCloud) ...[
          SizedBox(height: AppSpacing.sm.h),
          Text(
            'ออฟไลน์อยู่ จึงแสดงเฉพาะบิลที่บันทึกบนเครื่องนี้ และยังโหลดประวัติแต้มไม่ได้',
            style: AppTypography.bodyS,
          ),
        ],
        SizedBox(height: AppSpacing.md.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CommonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ข้อมูลสมาชิก', style: AppTypography.headingH4),
                    SizedBox(height: AppSpacing.md.h),
                    Row(
                      children: [
                        Expanded(
                          child: _Field(
                            label: 'เบอร์โทร',
                            value: member.phone.isEmpty ? '-' : member.phone,
                          ),
                        ),
                        Expanded(
                          child: _Field(
                            label: 'อีเมล',
                            value: (member.email ?? '').trim().isEmpty
                                ? '-'
                                : member.email!.trim(),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _Field(
                            label: 'กลุ่มสมาชิก',
                            value: customerGroupLabel(member.customerGroup),
                          ),
                        ),
                        Expanded(
                          child: _Field(
                            label: 'เป็นสมาชิกตั้งแต่',
                            value: member.createdAt.toThaiDateTimeRow(),
                          ),
                        ),
                      ],
                    ),
                    _Field(
                      label: 'สถานะหน้าขาย',
                      value: member.isActive
                          ? 'สแกนบัตรแล้วเลือกสมาชิกได้'
                          : 'ปิดใช้แล้ว เลือกตอนขายไม่ได้',
                    ),
                    if (member.note.trim().isNotEmpty)
                      _Field(label: 'หมายเหตุ', value: member.note.trim()),
                  ],
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md.w),
            SizedBox(
              width: 200.w,
              child: CommonCard(
                child: Column(
                  children: [
                    Text('สแกนหน้าขาย', style: AppTypography.headingH4),
                    SizedBox(height: AppSpacing.sm.h),
                    Container(
                      padding: EdgeInsets.all(AppSpacing.sm.w),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.md.r),
                      ),
                      child: QrImageView(
                        data: 'POSCU:${member.code}',
                        size: 132.w,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm.h),
                    Text('POSCU:${member.code}', style: AppTypography.bodyS),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (dashboard.stampCards.isNotEmpty) ...[
          SizedBox(height: AppSpacing.md.h),
          CommonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('บัตรสะสมซักผ้า', style: AppTypography.headingH4),
                SizedBox(height: AppSpacing.md.h),
                MemberStampCardGrid(cards: dashboard.stampCards),
              ],
            ),
          ),
        ],
        SizedBox(height: AppSpacing.md.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CommonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ประวัติการซื้อ', style: AppTypography.headingH4),
                    SizedBox(height: AppSpacing.xs.h),
                    Text(
                      'กดบิลเพื่อดูรายการสินค้าและส่วนลด',
                      style: AppTypography.bodyS,
                    ),
                    SizedBox(height: AppSpacing.sm.h),
                    if (dashboard.sales.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: AppSpacing.md.h,
                        ),
                        child: Text(
                          'ยังไม่มีบิลของสมาชิกนี้',
                          style: AppTypography.bodyS,
                        ),
                      )
                    else
                      ...dashboard.sales.map(
                        (sale) => InkWell(
                          onTap: () => MemberSaleDialog.show(context, sale),
                          borderRadius: BorderRadius.circular(AppRadius.sm.r),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.sm.h,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sale.billLabel,
                                        style: AppTypography.bodyM.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${sale.createdAt.toThaiDateTimeRow()} · ${paymentMethodLabel(sale.paymentMethod)}',
                                        style: AppTypography.bodyS,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '฿${sale.totalAmount.toStringAsFixed(2)}',
                                      style: AppTypography.headingH4,
                                    ),
                                    Text(
                                      sale.isCompleted
                                          ? 'ชำระแล้ว'
                                          : 'ยกเลิกแล้ว',
                                      style: AppTypography.bodyS.copyWith(
                                        color: sale.isCompleted
                                            ? AppColors.successDark
                                            : AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md.w),
            Expanded(
              child: CommonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ประวัติแต้ม', style: AppTypography.headingH4),
                    SizedBox(height: AppSpacing.sm.h),
                    if (!dashboard.historyFromCloud)
                      Text(
                        'ต้องออนไลน์เพื่อดูประวัติแต้ม',
                        style: AppTypography.bodyS,
                      )
                    else if (dashboard.ledger.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: AppSpacing.md.h,
                        ),
                        child: Text(
                          'ยังไม่มีรายการแต้ม',
                          style: AppTypography.bodyS,
                        ),
                      )
                    else
                      ...dashboard.ledger.map(
                        (entry) => Padding(
                          padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pointLedgerReasonLabel(entry.reason),
                                      style: AppTypography.bodyM,
                                    ),
                                    Text(
                                      [
                                        if (entry.createdAt != null)
                                          entry.createdAt!.toThaiDateTimeRow(),
                                        if ((entry.saleId ?? '').isNotEmpty)
                                          'บิล ${entry.saleId!.length <= 8 ? entry.saleId : entry.saleId!.substring(0, 8)}',
                                        entry.source == 'web'
                                            ? 'เว็บ'
                                            : 'แท็บเล็ต',
                                      ].join(' · '),
                                      style: AppTypography.bodyS,
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${entry.delta > 0 ? '+' : ''}${entry.delta}',
                                    style: AppTypography.headingH4.copyWith(
                                      color: entry.delta >= 0
                                          ? AppColors.successDark
                                          : AppColors.error,
                                    ),
                                  ),
                                  if (entry.balanceAfter != null)
                                    Text(
                                      'คงเหลือ ${entry.balanceAfter}',
                                      style: AppTypography.bodyS,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.tone, this.foreground});

  final String label;
  final Color? tone;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: tone ?? AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.pill.r),
      ),
      child: Text(
        label,
        style: AppTypography.captionM.copyWith(
          color: foreground ?? AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.hint,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      padding: EdgeInsets.all(AppSpacing.md.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 32.w,
            child: Row(
              children: [
                Container(
                  width: 32.w,
                  height: 32.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(AppRadius.sm.r),
                  ),
                  child: Icon(icon, size: 18.sp, color: iconColor),
                ),
                SizedBox(width: AppSpacing.sm.w),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyS,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          SizedBox(
            height: 22.h,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.headingH3.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          SizedBox(height: AppSpacing.xs.h),
          SizedBox(
            height: 40.h,
            child: Text(
              hint,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyS,
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.bodyS),
          SizedBox(height: 2.h),
          Text(value, style: AppTypography.bodyM),
        ],
      ),
    );
  }
}
