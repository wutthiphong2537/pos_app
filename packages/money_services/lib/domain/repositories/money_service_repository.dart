import '../entities/money_service_order.dart';
import '../entities/money_service_settings.dart';
import '../entities/money_service_type.dart';

class CreateMoneyServiceOrderInput {
  const CreateMoneyServiceOrderInput({
    required this.type,
    required this.principalSatang,
    required this.feeDiscountSatang,
    required this.phone,
    required this.carrierId,
    required this.bankName,
    required this.bankAccountNumber,
    required this.note,
    required this.cashierUid,
    required this.cashierName,
  });

  final MoneyServiceType type;
  final int principalSatang;

  /// Requested fee discount in satang (clamped to base fee on create).
  final int feeDiscountSatang;
  final String? phone;
  final String? carrierId;
  final String? bankName;
  final String? bankAccountNumber;
  final String note;
  final String cashierUid;
  final String cashierName;
}

abstract interface class MoneyServiceRepository {
  /// Reads local fee settings. When [syncRemote] is true, pulls
  /// `settings/money_services` from Firebase first (best-effort).
  Future<MoneyServiceSettings> getSettings({bool syncRemote = false});

  Future<MoneyServiceOrder> createOrder(CreateMoneyServiceOrderInput input);

  /// Live list of local orders for the calendar day of [day] (device local TZ).
  Stream<List<MoneyServiceOrder>> watchOrdersForDay(DateTime day);
}
