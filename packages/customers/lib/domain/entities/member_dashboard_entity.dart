import 'member_entity.dart';
import 'member_point_ledger_entity.dart';
import 'member_sale_entity.dart';
import 'member_stamp_card_entity.dart';

class MemberDashboardEntity {
  const MemberDashboardEntity({
    required this.member,
    required this.sales,
    required this.purchases,
    required this.ledger,
    required this.points,
    required this.stampCards,
    required this.historyFromCloud,
  });

  final MemberEntity member;
  final List<MemberSaleEntity> sales;
  final MemberPurchaseSummary purchases;
  final List<MemberPointLedgerEntity> ledger;
  final MemberPointsSummary points;
  final List<MemberStampCardEntity> stampCards;
  final bool historyFromCloud;
}
