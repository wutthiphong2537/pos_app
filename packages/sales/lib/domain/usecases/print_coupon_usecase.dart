import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../coupons/coupon_engine.dart';
import '../coupons/coupon_print.dart';
import '../repositories/receipt_printer.dart';

@injectable
class PrintCouponUseCase {
  const PrintCouponUseCase(this._printer, this._storeSettings);

  final ReceiptPrinter _printer;
  final StoreSettingsRepository _storeSettings;

  Future<void> call({
    required String code,
    required CouponCampaignRule campaign,
    int copies = 1,
    String? headerText,
  }) async {
    final store = await _storeSettings.getStoreSettings();
    final body = formatCouponSlip(
      storeName: store.storeName,
      campaign: campaign,
      code: code,
      headerText: headerText,
    );
    final payload = couponPrintBarcode(code);
    final count = copies.clamp(1, 20);
    for (var i = 0; i < count; i++) {
      await _printer.printCoupon(
        storeName: store.storeName,
        body: body,
        barcodePayload: payload,
      );
    }
  }
}
