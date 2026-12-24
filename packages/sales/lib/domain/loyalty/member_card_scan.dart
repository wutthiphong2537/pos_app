/// Prefix for membership QR — mirrors web `POSCU:` and tablet `POSLOC:`.
abstract final class MemberCardScanPrefix {
  static const posCu = 'POSCU:';
}

/// Returns member `code` when [scanValue] is a membership card payload.
String? parseMemberCardCode(String scanValue) {
  final trimmed = scanValue.trim();
  if (!trimmed.startsWith(MemberCardScanPrefix.posCu)) {
    return null;
  }
  final code = trimmed.substring(MemberCardScanPrefix.posCu.length).trim();
  return code.isEmpty ? null : code;
}
