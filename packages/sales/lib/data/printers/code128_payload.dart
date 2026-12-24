/// Code 128 on ESC/POS and iMin needs a code-set selector.
///
/// Without `{B`, printers consume the first two characters, so `POSCP:...`
/// comes out of the scanner as `SCP:...`.
String code128PrinterPayload(String data) {
  return '{B${data.replaceAll('{', '{{')}';
}
