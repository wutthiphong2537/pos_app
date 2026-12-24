/// Prefix for coupon barcodes — distinct from member cards `POSCU:`.
abstract final class CouponScanPrefix {
  static const posCp = 'POSCP:';
}

final _couponCodePattern = RegExp(r'^[A-Z0-9]{4,20}$');

String normalizeCouponCode(String raw) =>
    raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');

bool isValidCouponCode(String code) => _couponCodePattern.hasMatch(code);

/// Returns coupon `code` when [scanValue] is a coupon barcode payload.
///
/// Accepts `POSCP:` and a truncated prefix such as `SCP:` from slips printed
/// before Code 128 included the `{B` selector.
String? parseCouponScan(String scanValue) {
  var trimmed = scanValue.trim();
  final upper = trimmed.toUpperCase();
  if (upper.startsWith('{A') ||
      upper.startsWith('{B') ||
      upper.startsWith('{C')) {
    trimmed = trimmed.substring(2).trim();
  }

  final normalized = trimmed.toUpperCase();
  final prefix = _couponPrefix(normalized);
  if (prefix == null) {
    return null;
  }
  final code = normalizeCouponCode(trimmed.substring(prefix.length));
  if (!isValidCouponCode(code)) {
    return null;
  }
  return code;
}

String? _couponPrefix(String normalized) {
  const full = CouponScanPrefix.posCp;
  for (var start = 0; start < full.length - 1; start++) {
    final prefix = full.substring(start);
    if (normalized.startsWith(prefix)) {
      return prefix;
    }
  }
  return null;
}

String couponBarcodePayload(String code) =>
    '${CouponScanPrefix.posCp}${normalizeCouponCode(code)}';
