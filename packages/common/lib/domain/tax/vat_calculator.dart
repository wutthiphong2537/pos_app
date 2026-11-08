class VatLine {
  const VatLine({required this.amount, required this.isVatable});

  /// Line amount including VAT (selling prices are VAT-inclusive).
  final double amount;
  final bool isVatable;
}

class VatBreakdown {
  const VatBreakdown({
    required this.vatRate,
    required this.vatableAmount,
    required this.vatAmount,
    required this.exemptAmount,
  });

  static const zero = VatBreakdown(
    vatRate: 0,
    vatableAmount: 0,
    vatAmount: 0,
    exemptAmount: 0,
  );

  final double vatRate;

  /// Sum of VAT-able lines, VAT included.
  final double vatableAmount;
  final double vatAmount;
  final double exemptAmount;

  double get netOfVat => _round2(vatableAmount - vatAmount);

  double get total => _round2(vatableAmount + exemptAmount);
}

abstract final class VatCalculator {
  /// Extracts VAT once per bill from VAT-inclusive line amounts.
  static VatBreakdown fromInclusiveLines(
    Iterable<VatLine> lines, {
    required double vatRate,
  }) {
    var vatable = 0.0;
    var exempt = 0.0;
    for (final line in lines) {
      if (line.isVatable) {
        vatable += line.amount;
      } else {
        exempt += line.amount;
      }
    }
    vatable = _round2(vatable);
    exempt = _round2(exempt);
    final vat = vatRate <= 0 ? 0.0 : _round2(vatable * vatRate / (100 + vatRate));
    return VatBreakdown(
      vatRate: vatRate,
      vatableAmount: vatable,
      vatAmount: vat,
      exemptAmount: exempt,
    );
  }
}

double _round2(double value) => (value * 100).roundToDouble() / 100;
