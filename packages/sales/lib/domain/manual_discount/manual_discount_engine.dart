import '../promotions/promotion_engine.dart';

enum ManualDiscountKind { none, amount, percent }

ManualDiscountKind parseManualDiscountKind(String? raw) => switch (raw) {
  'amount' => ManualDiscountKind.amount,
  'percent' => ManualDiscountKind.percent,
  _ => ManualDiscountKind.none,
};

extension ManualDiscountKindX on ManualDiscountKind {
  String? get storageValue => switch (this) {
    ManualDiscountKind.none => null,
    ManualDiscountKind.amount => 'amount',
    ManualDiscountKind.percent => 'percent',
  };
}

class ManualDiscountRules {
  const ManualDiscountRules({
    required this.enabled,
    required this.requireReason,
    required this.cashierMaxLineBaht,
    required this.cashierMaxBillBaht,
    required this.cashierMaxTotalBaht,
  });

  final bool enabled;
  final bool requireReason;
  final double cashierMaxLineBaht;
  final double cashierMaxBillBaht;
  final double cashierMaxTotalBaht;

  static const defaults = ManualDiscountRules(
    enabled: true,
    requireReason: true,
    cashierMaxLineBaht: 20,
    cashierMaxBillBaht: 50,
    cashierMaxTotalBaht: 50,
  );
}

class ManualDiscountLineInput {
  const ManualDiscountLineInput({
    required this.productId,
    required this.lineBaht,
    required this.kind,
    required this.value,
    this.reason,
  });

  final String productId;
  final double lineBaht;
  final ManualDiscountKind kind;
  final double value;
  final String? reason;
}

class ManualDiscountLineResult {
  const ManualDiscountLineResult({
    required this.productId,
    required this.discountBaht,
    this.reason,
  });

  final String productId;
  final double discountBaht;
  final String? reason;
}

class ManualDiscountApplyResult {
  const ManualDiscountApplyResult({
    required this.lines,
    required this.lineDiscountBaht,
    required this.billDiscountBaht,
    this.billReason,
  });

  static const empty = ManualDiscountApplyResult(
    lines: [],
    lineDiscountBaht: 0,
    billDiscountBaht: 0,
  );

  final List<ManualDiscountLineResult> lines;
  final double lineDiscountBaht;
  final double billDiscountBaht;
  final String? billReason;

  double get totalBaht => lineDiscountBaht + billDiscountBaht;

  double afterManualBaht(double afterPromoBaht) =>
      (afterPromoBaht - totalBaht).clamp(0, afterPromoBaht);
}

int _bahtToSatang(double baht) => bahtToSatang(baht);

double _satangToBaht(int satang) => satangToBaht(satang);

int computeManualDiscountSatang({
  required ManualDiscountKind kind,
  required double value,
  required int baseSatang,
}) {
  if (baseSatang <= 0 || kind == ManualDiscountKind.none || value <= 0) {
    return 0;
  }
  final raw = switch (kind) {
    ManualDiscountKind.percent =>
      ((baseSatang * value.clamp(0, 100)) / 100).round(),
    ManualDiscountKind.amount => _bahtToSatang(value),
    ManualDiscountKind.none => 0,
  };
  return raw.clamp(0, baseSatang);
}

ManualDiscountApplyResult applyManualDiscounts({
  required List<ManualDiscountLineInput> lines,
  required double afterPromoBaht,
  ManualDiscountKind billKind = ManualDiscountKind.none,
  double billValue = 0,
  String? billReason,
}) {
  var remaining = _bahtToSatang(afterPromoBaht).clamp(0, 1 << 30);
  final appliedLines = <ManualDiscountLineResult>[];
  var lineDiscountSatang = 0;

  for (final line in lines) {
    final requested = computeManualDiscountSatang(
      kind: line.kind,
      value: line.value,
      baseSatang: _bahtToSatang(line.lineBaht),
    );
    final applied = requested.clamp(0, remaining);
    remaining -= applied;
    lineDiscountSatang += applied;
    if (applied > 0) {
      appliedLines.add(
        ManualDiscountLineResult(
          productId: line.productId,
          discountBaht: _satangToBaht(applied),
          reason: line.reason,
        ),
      );
    }
  }

  final billRequested = computeManualDiscountSatang(
    kind: billKind,
    value: billValue,
    baseSatang: remaining,
  );
  remaining -= billRequested;

  return ManualDiscountApplyResult(
    lines: appliedLines,
    lineDiscountBaht: _satangToBaht(lineDiscountSatang),
    billDiscountBaht: _satangToBaht(billRequested),
    billReason: billReason,
  );
}

bool exceedsCashierManualDiscountLimit({
  required ManualDiscountRules rules,
  required ManualDiscountApplyResult applied,
}) => manualDiscountLimitError(rules: rules, applied: applied) != null;

String? manualDiscountLimitError({
  required ManualDiscountRules rules,
  required ManualDiscountApplyResult applied,
}) {
  if (applied.totalBaht <= 0) return null;
  if (!rules.enabled) return 'ร้านปิดการลดมือแล้ว';
  for (final line in applied.lines) {
    if (_bahtToSatang(line.discountBaht) >
        _bahtToSatang(rules.cashierMaxLineBaht)) {
      return 'ส่วนลดรายชิ้นเกินวงเงิน สูงสุด ${rules.cashierMaxLineBaht.toStringAsFixed(2)} ฿';
    }
  }
  if (_bahtToSatang(applied.billDiscountBaht) >
      _bahtToSatang(rules.cashierMaxBillBaht)) {
    return 'ส่วนลดท้ายบิลเกินวงเงิน สูงสุด ${rules.cashierMaxBillBaht.toStringAsFixed(2)} ฿';
  }
  if (_bahtToSatang(applied.totalBaht) >
      _bahtToSatang(rules.cashierMaxTotalBaht)) {
    return 'ส่วนลดรวมเกินวงเงิน สูงสุด ${rules.cashierMaxTotalBaht.toStringAsFixed(2)} ฿';
  }
  return null;
}

double manualDiscountBaht({
  required ManualDiscountKind kind,
  required double value,
  required double baseBaht,
}) {
  return _satangToBaht(
    computeManualDiscountSatang(
      kind: kind,
      value: value,
      baseSatang: _bahtToSatang(baseBaht),
    ),
  );
}

String? validateManualDiscountReasons({
  required ManualDiscountRules rules,
  required ManualDiscountApplyResult applied,
}) {
  if (!rules.requireReason || applied.totalBaht <= 0) return null;
  for (final line in applied.lines) {
    if ((line.reason ?? '').trim().isEmpty) {
      return 'กรุณาระบุเหตุผลส่วนลดรายชิ้น';
    }
  }
  if (applied.billDiscountBaht > 0 &&
      (applied.billReason ?? '').trim().isEmpty) {
    return 'กรุณาระบุเหตุผลส่วนลดท้ายบิล';
  }
  return null;
}

const kManualDiscountReasonPresets = [
  'ลูกค้าประจำ',
  'สินค้าชำรุด/ใกล้หมดอายุ',
  'ปรับราคา',
  'อื่นๆ',
];
