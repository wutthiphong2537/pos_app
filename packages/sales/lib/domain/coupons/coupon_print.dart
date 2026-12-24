import 'coupon_code.dart';
import 'coupon_engine.dart';

class CouponPrintJob {
  const CouponPrintJob({
    required this.code,
    required this.campaign,
    this.copies = 1,
  });

  final String code;
  final CouponCampaignRule campaign;
  final int copies;
}

String describeCouponDeal(CouponCampaignRule campaign) =>
    campaign.discountType == 'percent'
    ? 'ลด ${campaign.percent ?? 0}%'
          '${campaign.maxDiscountSatang == null ? '' : ' สูงสุด ${(campaign.maxDiscountSatang! / 100).toStringAsFixed(2)} บาท'}'
    : 'ลด ${((campaign.amountSatang ?? 0) / 100).toStringAsFixed(2)} บาท';

String describeCouponScope(CouponCampaignRule campaign) =>
    switch (campaign.scope) {
      'product' => 'ลดเฉพาะสินค้าที่กำหนด',
      'category' => 'ลดเฉพาะหมวดที่กำหนด',
      _ => 'ลดท้ายบิล',
    };

String formatCouponSlip({
  required String storeName,
  required CouponCampaignRule campaign,
  required String code,
  String? headerText,
}) {
  final discount = describeCouponDeal(campaign);
  final scope = describeCouponScope(campaign);
  final minSpend = campaign.minSpendSatang;
  final expiry = campaign.endsAt;
  final header = headerText?.trim() ?? '';
  final buffer = StringBuffer()
    ..writeln(storeName)
    ..writeln('คูปองส่วนลด');
  if (header.isNotEmpty) buffer.writeln(header);
  buffer
    ..writeln(campaign.name)
    ..writeln(discount)
    ..writeln(scope);
  if (minSpend != null && minSpend > 0) {
    buffer.writeln('ขั้นต่ำหลังโปร ${(minSpend / 100).toStringAsFixed(2)} บาท');
  }
  if (expiry != null) {
    buffer.writeln(
      'หมดอายุ ${expiry.day.toString().padLeft(2, '0')}/'
      '${expiry.month.toString().padLeft(2, '0')}/${expiry.year}',
    );
  }
  buffer
    ..writeln('รหัส $code')
    ..writeln('ใช้ได้เฉพาะสมาชิก');
  return buffer.toString();
}

String couponPrintBarcode(String code) => couponBarcodePayload(code);
