import 'package:injectable/injectable.dart';

import '../coupons/coupon_engine.dart';
import '../repositories/coupon_repository.dart';
import '../repositories/sale_repository.dart';
import 'print_coupon_usecase.dart';

sealed class ReceiptCouponOutcome {
  const ReceiptCouponOutcome();
}

final class ReceiptCouponNotEligible extends ReceiptCouponOutcome {
  const ReceiptCouponNotEligible();
}

final class ReceiptCouponPrinted extends ReceiptCouponOutcome {
  const ReceiptCouponPrinted(this.code);

  final String code;
}

/// Unique code could not be issued (offline) or the printer failed.
final class ReceiptCouponSkipped extends ReceiptCouponOutcome {
  const ReceiptCouponSkipped(this.message);

  final String message;
}

class PrintReceiptCouponParams {
  const PrintReceiptCouponParams({
    required this.saleId,
    required this.totalAmount,
    required this.hasCustomer,
  });

  final String saleId;
  final double totalAmount;
  final bool hasCustomer;
}

/// One unique sub-coupon per qualifying bill, printed and cut separately.
@injectable
class PrintReceiptCouponUseCase {
  const PrintReceiptCouponUseCase(
    this._coupons,
    this._sales,
    this._printCoupon,
  );

  final CouponRepository _coupons;
  final SaleRepository _sales;
  final PrintCouponUseCase _printCoupon;

  Future<ReceiptCouponOutcome> call(PrintReceiptCouponParams params) async {
    final offer = await _coupons.findReceiptCouponOffer();
    if (offer == null) return const ReceiptCouponNotEligible();
    if (offer.membersOnly && !params.hasCustomer) {
      return const ReceiptCouponNotEligible();
    }
    final totalSatang = (params.totalAmount * 100).round();
    if (offer.minSpendSatang <= 0 || totalSatang < offer.minSpendSatang) {
      return const ReceiptCouponNotEligible();
    }
    final campaign = offer.campaign;
    if (!_isLive(campaign, DateTime.now())) {
      return const ReceiptCouponNotEligible();
    }
    if (campaign.codeMode != 'unique') {
      return const ReceiptCouponSkipped(
        'คูปองท้ายใบเสร็จต้องเป็นแคมเปญรหัสไม่ซ้ำ',
      );
    }

    final String code;
    try {
      final issued = await _coupons.issueUniqueCoupons(
        campaignId: campaign.id,
        count: 1,
      );
      if (issued.isEmpty) {
        return const ReceiptCouponSkipped('ออกรหัสคูปองท้ายใบเสร็จไม่สำเร็จ');
      }
      code = issued.first.code;
    } on Object catch (error) {
      return ReceiptCouponSkipped('ข้ามคูปองท้ายใบเสร็จ: ${_message(error)}');
    }

    await _sales.attachReceiptCoupon(saleId: params.saleId, code: code);

    try {
      await _printCoupon(
        code: code,
        campaign: campaign,
        headerText: offer.headerText,
      );
    } on Object catch (error) {
      await _coupons.voidUnusedCoupon(code);
      return ReceiptCouponSkipped(
        'พิมพ์คูปองท้ายใบเสร็จไม่สำเร็จ: ${_message(error)}',
      );
    }
    return ReceiptCouponPrinted(code);
  }

  bool _isLive(CouponCampaignRule campaign, DateTime now) {
    if (!campaign.isActive) return false;
    final startsAt = campaign.startsAt;
    if (startsAt != null && now.isBefore(startsAt)) return false;
    final endsAt = campaign.endsAt;
    return endsAt == null || !now.isAfter(endsAt);
  }

  String _message(Object error) =>
      error.toString().replaceFirst('Exception: ', '');
}
