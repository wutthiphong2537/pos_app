final RegExp _posSkuPattern = RegExp(r'^PD\d{2}(\d{6})$');

String _thaiYearTwoDigits(DateTime date) {
  final buddhistYear = date.year + 543;
  return (buddhistYear % 100).toString().padLeft(2, '0');
}

/// POS master SKU: `PD` + Buddhist year (2 digits) + global 6-digit sequence.
String suggestNextProductSku(
  Iterable<String?> skus, {
  DateTime? now,
}) {
  final clock = now ?? DateTime.now();
  var maxSequence = 0;
  for (final raw in skus) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) continue;
    final match = _posSkuPattern.firstMatch(value);
    if (match == null) continue;
    final sequence = int.parse(match.group(1)!);
    if (sequence > maxSequence) maxSequence = sequence;
  }
  final nextSequence = maxSequence + 1;
  final yearPart = _thaiYearTwoDigits(clock);
  return 'PD$yearPart${nextSequence.toString().padLeft(6, '0')}';
}