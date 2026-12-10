enum MoneyServiceType {
  topup,
  transfer,
  deposit,
  withdraw,
  billpay;

  static const displayOrder = [
    MoneyServiceType.topup,
    MoneyServiceType.transfer,
    MoneyServiceType.deposit,
    MoneyServiceType.withdraw,
    MoneyServiceType.billpay,
  ];

  /// UI tabs: เติมเงิน / ฝาก-โอน-ถอน / จ่ายบิล
  static const tabOrder = [
    MoneyServiceTab.topup,
    MoneyServiceTab.cashMove,
    MoneyServiceTab.billpay,
  ];

  String get label => switch (this) {
        MoneyServiceType.topup => 'เติมเงิน',
        MoneyServiceType.transfer => 'โอน',
        MoneyServiceType.deposit => 'ฝาก',
        MoneyServiceType.withdraw => 'ถอน',
        MoneyServiceType.billpay => 'จ่ายบิลค่าน้ำ-ค่าไฟ',
      };

  /// Short label for chips inside cash-move tab.
  String get shortLabel => switch (this) {
        MoneyServiceType.topup => 'เติมเงิน',
        MoneyServiceType.transfer => 'โอน',
        MoneyServiceType.deposit => 'ฝาก',
        MoneyServiceType.withdraw => 'ถอน',
        MoneyServiceType.billpay => 'จ่ายบิล',
      };

  MoneyServiceTab get tab => switch (this) {
        MoneyServiceType.topup => MoneyServiceTab.topup,
        MoneyServiceType.transfer ||
        MoneyServiceType.deposit ||
        MoneyServiceType.withdraw =>
          MoneyServiceTab.cashMove,
        MoneyServiceType.billpay => MoneyServiceTab.billpay,
      };

  bool get isCashMove => tab == MoneyServiceTab.cashMove;

  static MoneyServiceType? tryParse(String? value) {
    if (value == null) return null;
    for (final type in MoneyServiceType.values) {
      if (type.name == value) return type;
    }
    return null;
  }
}

enum MoneyServiceTab {
  topup,
  cashMove,
  billpay;

  String get label => switch (this) {
        MoneyServiceTab.topup => 'เติมเงิน',
        MoneyServiceTab.cashMove => 'ฝาก / โอน / ถอน',
        MoneyServiceTab.billpay => 'จ่ายบิล',
      };

  /// Default type when switching into this tab.
  MoneyServiceType get defaultType => switch (this) {
        MoneyServiceTab.topup => MoneyServiceType.topup,
        MoneyServiceTab.cashMove => MoneyServiceType.transfer,
        MoneyServiceTab.billpay => MoneyServiceType.billpay,
      };

  List<MoneyServiceType> get types => switch (this) {
        MoneyServiceTab.topup => const [MoneyServiceType.topup],
        MoneyServiceTab.cashMove => const [
            MoneyServiceType.deposit,
            MoneyServiceType.transfer,
            MoneyServiceType.withdraw,
          ],
        MoneyServiceTab.billpay => const [MoneyServiceType.billpay],
      };
}
