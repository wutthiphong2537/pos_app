import 'package:equatable/equatable.dart';

class StoreSettings extends Equatable {
  const StoreSettings({
    this.storeName = defaultStoreName,
    this.branchLabel = 'สำนักงานใหญ่',
    this.taxId = '',
    this.address = '',
    this.phone = '',
    this.posCode = '01',
    this.vatRegistered = false,
    this.vatRate = defaultVatRate,
  });

  static const defaultStoreName = 'POS MINI MART';
  static const defaultVatRate = 7.0;

  final String storeName;
  final String branchLabel;
  final String taxId;
  final String address;
  final String phone;
  final String posCode;
  final bool vatRegistered;
  final double vatRate;

  bool get hasValidTaxId => RegExp(r'^\d{13}$').hasMatch(taxId);

  StoreSettings copyWith({
    String? storeName,
    String? branchLabel,
    String? taxId,
    String? address,
    String? phone,
    String? posCode,
    bool? vatRegistered,
    double? vatRate,
  }) {
    return StoreSettings(
      storeName: storeName ?? this.storeName,
      branchLabel: branchLabel ?? this.branchLabel,
      taxId: taxId ?? this.taxId,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      posCode: posCode ?? this.posCode,
      vatRegistered: vatRegistered ?? this.vatRegistered,
      vatRate: vatRate ?? this.vatRate,
    );
  }

  @override
  List<Object?> get props => [
        storeName,
        branchLabel,
        taxId,
        address,
        phone,
        posCode,
        vatRegistered,
        vatRate,
      ];
}
