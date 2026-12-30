class MemberPointLedgerEntity {
  const MemberPointLedgerEntity({
    required this.id,
    required this.delta,
    required this.reason,
    required this.source,
    this.balanceAfter,
    this.saleId,
    this.createdAt,
  });

  final String id;
  final int delta;
  final int? balanceAfter;
  final String reason;
  final String? saleId;
  final String source;
  final DateTime? createdAt;
}

class MemberPointsSummary {
  const MemberPointsSummary({
    required this.earned,
    required this.redeemed,
    required this.adjusted,
  });

  final int earned;
  final int redeemed;
  final int adjusted;
}

MemberPointsSummary summarizeMemberPoints(
  List<MemberPointLedgerEntity> entries,
) {
  var earned = 0;
  var redeemed = 0;
  var adjusted = 0;
  for (final entry in entries) {
    if (entry.reason == 'sale_earn') {
      earned += entry.delta > 0 ? entry.delta : 0;
    } else if (entry.reason == 'sale_redeem') {
      redeemed += entry.delta < 0 ? -entry.delta : 0;
    } else if (entry.reason == 'manual_adjust' || entry.reason == 'opening') {
      adjusted += entry.delta;
    }
  }
  return MemberPointsSummary(
    earned: earned,
    redeemed: redeemed,
    adjusted: adjusted,
  );
}
