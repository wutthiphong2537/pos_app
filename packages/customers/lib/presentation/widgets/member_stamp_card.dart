import 'dart:math' as math;

import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/member_stamp_card_entity.dart';

const _denseGoal = 15;
final _laundryName = RegExp('ซัก|laundry|wash', caseSensitive: false);

/// Lays stamp cards out in equal-height rows.
class MemberStampCardGrid extends StatelessWidget {
  const MemberStampCardGrid({required this.cards, super.key});

  final List<MemberStampCardEntity> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = AppSpacing.md.r;
        final minWidth = 250.r;
        final columns = ((constraints.maxWidth + gap) / (minWidth + gap))
            .floor()
            .clamp(1, 3);
        final cardWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Column(
          children: [
            for (var start = 0; start < cards.length; start += columns) ...[
              if (start > 0) SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + columns; i++) ...[
                      if (i > start) SizedBox(width: gap),
                      Expanded(
                        child: i < cards.length
                            ? MemberStampCard(card: cards[i], width: cardWidth)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class MemberStampCard extends StatelessWidget {
  const MemberStampCard({required this.card, required this.width, super.key});

  final MemberStampCardEntity card;
  final double width;

  @override
  Widget build(BuildContext context) {
    final palette = StampCardPalette.of(card.color);
    final radius = BorderRadius.circular(22.r);
    final filled = card.filledStamps;
    final padding = AppSpacing.md.r;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.bgFrom, palette.bgMid, palette.bgTo],
          stops: const [0, 0.45, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: palette.accent.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned(
              top: -56.r,
              right: -56.r,
              child: _Bubble(size: 112.r, alpha: 0.75),
            ),
            Positioned(
              top: 30.r,
              right: 8.r,
              child: _Bubble(size: 60.r, alpha: 0.45),
            ),
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(
                          color: palette.accent,
                          borderRadius: BorderRadius.circular(13.r),
                          boxShadow: [
                            BoxShadow(
                              color: palette.accent.withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          _laundryName.hasMatch(card.name)
                              ? Icons.local_laundry_service_outlined
                              : Icons.loyalty_outlined,
                          size: 22.r,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 10.r),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyM.copyWith(
                                fontSize: 15.sp,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                                color: palette.ink,
                              ),
                            ),
                            Text(
                              'สะสมครบ ${card.goal} ครั้ง รับของรางวัล',
                              style: AppTypography.bodyS.copyWith(
                                color: palette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.r),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.r,
                          vertical: 4.r,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$filled/${card.goal}',
                          style: AppTypography.bodyM.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: palette.accentDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.r),
                  if (card.hasRewards) ...[
                    _RewardStrip(card: card, palette: palette),
                    SizedBox(height: 12.r),
                  ],
                  _StampGrid(
                    goal: card.goal,
                    filled: filled,
                    palette: palette,
                    width: width - padding * 2,
                  ),
                  SizedBox(height: 12.r),
                  const Spacer(),
                  _RewardFooter(card: card, palette: palette),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
  }
}

class _StampGrid extends StatelessWidget {
  const _StampGrid({
    required this.goal,
    required this.filled,
    required this.palette,
    required this.width,
  });

  final int goal;
  final int filled;
  final StampCardPalette palette;
  final double width;

  @override
  Widget build(BuildContext context) {
    final dense = goal > _denseGoal;
    final columns = dense ? 8 : 5;
    final rows = (goal / columns).ceil();
    final inset = 10.r;
    final cell = (width - inset * 2) / columns;
    final size = math.max(
      12.0,
      math.min(dense ? 26.r : 40.r, cell - (dense ? 4.r : 6.r)),
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: inset,
        vertical: dense ? 10.r : 12.r,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          for (var row = 0; row < rows; row++) ...[
            if (row > 0) SizedBox(height: dense ? 6.r : 10.r),
            Row(
              children: [
                for (var i = row * columns; i < (row + 1) * columns; i++)
                  Expanded(
                    child: Center(
                      child: SizedBox.square(
                        dimension: size,
                        child: i < goal
                            ? _StampSlot(
                                index: i + 1,
                                size: size,
                                filled: i < filled,
                                isReward: i == goal - 1,
                                palette: palette,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StampSlot extends StatelessWidget {
  const _StampSlot({
    required this.index,
    required this.size,
    required this.filled,
    required this.isReward,
    required this.palette,
  });

  final int index;
  final double size;
  final bool filled;
  final bool isReward;
  final StampCardPalette palette;

  @override
  Widget build(BuildContext context) {
    final iconSize = size * 0.5;
    if (filled) {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.accentLight, palette.accent],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
            width: size * 0.06,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.accent.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Transform.rotate(
          angle: (index.isEven ? 8 : -10) * math.pi / 180,
          child: Icon(Icons.star_rounded, size: iconSize, color: Colors.white),
        ),
      );
    }

    return CustomPaint(
      foregroundPainter: _DashedCirclePainter(
        color: isReward ? palette.rewardBorder : palette.slotBorder,
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isReward ? palette.rewardBg : palette.slotBg,
        ),
        child: isReward
            ? Icon(
                Icons.card_giftcard_rounded,
                size: iconSize,
                color: palette.rewardInk,
              )
            : Text(
                '$index',
                style: AppTypography.bodyS.copyWith(
                  fontSize: math.max(9, size * 0.32),
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: palette.slotText,
                ),
              ),
      ),
    );
  }
}

class _RewardStrip extends StatelessWidget {
  const _RewardStrip({required this.card, required this.palette});

  final MemberStampCardEntity card;
  final StampCardPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 10.r),
      decoration: BoxDecoration(
        color: palette.rewardBg,
        border: Border.all(color: palette.rewardBorder, width: 1.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: palette.rewardTile,
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(
              Icons.card_giftcard_rounded,
              size: 20.r,
              color: palette.rewardInk,
            ),
          ),
          SizedBox(width: 10.r),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'มีสิทธิ์พร้อมใช้ ${card.rewards} ครั้ง',
                  style: AppTypography.bodyM.copyWith(
                    fontSize: 14.sp,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: palette.rewardInk,
                  ),
                ),
                Text(
                  'รับ ${card.rewardLabel}',
                  style: AppTypography.bodyS.copyWith(
                    height: 1.45,
                    color: palette.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardFooter extends StatelessWidget {
  const _RewardFooter({required this.card, required this.palette});

  final MemberStampCardEntity card;
  final StampCardPalette palette;

  @override
  Widget build(BuildContext context) {
    const strong = TextStyle(fontWeight: FontWeight.w600);
    final spans = <InlineSpan>[
      if (card.balance < 0)
        TextSpan(
          text: 'ค้างชดเชย ${-card.balance} ตรา',
          style: strong.copyWith(color: const Color(0xFFC62828)),
        )
      else ...[
        TextSpan(text: 'อีก ${card.goal - card.stamps} ครั้ง', style: strong),
        TextSpan(
          text: card.hasRewards
              ? ' รับเพิ่มอีก 1 สิทธิ์'
              : ' รับ ${card.rewardLabel}',
        ),
      ],
    ];

    return Row(
      children: [
        Container(
          width: 32.r,
          height: 32.r,
          decoration: BoxDecoration(
            color: palette.rewardTile,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            Icons.card_giftcard_rounded,
            size: 18.r,
            color: palette.rewardInk,
          ),
        ),
        SizedBox(width: 10.r),
        Expanded(
          child: Text.rich(
            TextSpan(children: spans),
            style: AppTypography.bodyS.copyWith(
              fontSize: 12.5.sp,
              height: 1.45,
              color: palette.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final radius = (size.shortestSide - paint.strokeWidth) / 2;
    if (radius <= 0) return;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final count = math.max(8, (2 * math.pi * radius / 6).floor());
    final step = 2 * math.pi / count;
    for (var i = 0; i < count; i++) {
      canvas.drawArc(rect, i * step, step * 0.58, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}
