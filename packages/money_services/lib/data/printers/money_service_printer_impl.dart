import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:sales/data/printers/imin_built_in_printer.dart';

import '../../domain/entities/money_service_order.dart';
import '../../domain/entities/money_service_type.dart';
import '../../domain/repositories/money_service_printer.dart';
import 'money_service_slip_formatter.dart';

@LazySingleton(as: MoneyServicePrinter)
class MoneyServicePrinterImpl implements MoneyServicePrinter {
  MoneyServicePrinterImpl(this._imin, this._printProfiles, this._storeSettings);

  final IminBuiltInPrinter _imin;
  final PrintProfileRepository _printProfiles;
  final StoreSettingsRepository _storeSettings;

  @override
  Future<void> printSlip(MoneyServiceOrder order) async {
    final store = await _storeSettings.getStoreSettings();
    final layout = order.type == MoneyServiceType.topup
        ? await _printProfiles.getActiveMoneyServiceReceiptLayout()
        : await _printProfiles.getActiveTransferReceiptLayout();
    final lines = MoneyServiceSlipFormatter.renderLines(
      order: order,
      store: store,
      layout: layout,
    );
    final status = await _imin.waitUntilReady();
    if (!status.ready) {
      throw const UnknownException(
        message: 'เครื่องพิมพ์ไม่พร้อม — ตรวจการเชื่อมต่อเครื่องพิมพ์',
      );
    }
    await _imin.printFormattedLines(lines, layout: layout);
  }
}
