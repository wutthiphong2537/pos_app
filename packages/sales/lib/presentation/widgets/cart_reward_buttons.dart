import 'dart:math' as math;

import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/cart_item_entity.dart';
import '../../domain/laundry/laundry_math.dart';

/// One redeem button per stamp card that has a reward available.
class CartRewardButtons extends StatelessWidget {
  const CartRewardButtons({
    required this.cards,
    required this.items,
    this.onUseReward,
    super.key,
  });

  final List<LaundryCardView> cards;
  final List<CartItemEntity> items;
  final ValueChanged<LaundryCardView>? onUseReward;

  int _usedFor(LaundryCardView card) => items
      .where(
        (entry) =>
            entry.laundryCardProductId == card.productId ||
            (entry.productId == card.rewardProductId &&
                entry.laundryCardProductId == null &&
                entry.productId == card.productId),
      )
      .fold<int>(
        0,
        (sum, entry) =>
            sum +
            entry.laundryFreeQuantity ~/
                math.max(1, entry.laundryRewardQuantity),
      );

  @override
  Widget build(BuildContext context) {
    final redeemable = cards.where((card) => card.rewards > 0).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < redeemable.length; i++) ...[
          if (i > 0) SizedBox(height: 6.h),
          _RewardButton(
            card: redeemable[i],
            used: _usedFor(redeemable[i]),
            onTap: onUseReward == null
                ? null
                : () => onUseReward!(redeemable[i]),
          ),
        ],
      ],
    );
  }
}

class _RewardButton extends StatelessWidget {
  const _RewardButton({required this.card, required this.used, this.onTap});

  final LaundryCardView card;
  final int used;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = StampCardPalette.of(card.color);
    final left = card.rewards - used;
    final done = left <= 0;
    final corner = 11.r;
    final radius = BorderRadius.circular(corner);
    final title = done
        ? 'ใช้สิทธิ์แล้ว $used ครั้ง'
        : used > 0
        ? 'ใช้อีก (ใช้แล้ว $used)'
        : 'ใช้สิทธิ์';

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: 42.h),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
        child: Row(
          children: [
            Container(
              width: 27.r,
              height: 27.r,
              decoration: BoxDecoration(
                color: done ? Colors.white : null,
                gradient: done
                    ? null
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [palette.accentLight, palette.accent],
                      ),
                borderRadius: BorderRadius.circular(9.r),
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.card_giftcard_rounded,
                size: 15.r,
                color: done ? palette.accentDark : Colors.white,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyS.copyWith(
                      fontSize: 11.5.sp,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: done ? palette.accentDark : palette.ink,
                    ),
                  ),
                  Text(
                    card.rewardLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyS.copyWith(
                      fontSize: 10.sp,
                      height: 1.4,
                      color: palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (!done) ...[
              SizedBox(width: 6.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$left ครั้ง',
                  style: AppTypography.bodyS.copyWith(
                    fontSize: 10.sp,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: palette.accentDark,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (done) {
      return CustomPaint(
        foregroundPainter: _DashedBorderPainter(
          color: palette.slotBorder,
          radius: corner,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.slotBg,
            borderRadius: radius,
          ),
          child: content,
        ),
      );
    }

    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: palette.slotBorder),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.bgFrom, palette.bgMid, palette.bgTo],
              stops: const [0, 0.55, 1],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned(
                  top: -24.r,
                  right: -24.r,
                  child: Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ),
                content,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 6) {
        canvas.drawPath(metric.extractPath(d, d + 3.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
